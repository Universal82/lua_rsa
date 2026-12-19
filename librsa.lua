local lib = {
    helpers = {}
};

function lib.encrypt(self, data)
    local bytes = { string.byte(data,1,-1) };
    local outBytes = {};
    for _,x in pairs(bytes) do
        table.insert(outBytes, lib.helpers.modPow(x,self.e,self.m));
    end
    return outBytes;
end

function lib.decrypt(self, data)
    local outBytes = {};
    for _,x in pairs(data) do
        table.insert(outBytes, lib.helpers.modPow(x,self.e,self.m));
    end
    return string.char(table.unpack(outBytes));
end

-- gcd
function lib.helpers.gcd(a, b)
    while b ~= 0 do
        a, b = b, a % b
    end
    return a
end

-- totient
function lib.helpers.totient(n)
    if n <= 0 then return 0 end
    
    local result = n
    local p = 2
    
    while p * p <= n do
        if n % p == 0 then
            while n % p == 0 do
                n = n / p
            end
            result = result - (result / p)
        end
        p = p + 1
    end

    if n > 1 then
        result = result - (result / n)
    end
    
    return math.floor(result)
end

-- modular power to help avoid overflows and stuff
-- I had to do it in Rust so I'm doing it here too
function lib.helpers.modPow(base, exponent, modulus)
    if modulus == 1 then return 0 end
    local result = 1
    base = base % modulus
    
    while exponent > 0 do
        if exponent % 2 == 1 then
            result = (result * base) % modulus
        end
        base = (base * base) % modulus
        exponent = math.floor(exponent / 2)
    end
    return result
end

function lib.helpers.modInverse(a, m)
    local t, newt = 0, 1
    local r, newr = m, a

    while newr ~= 0 do
        local quotient = math.floor(r / newr)
        t, newt = newt, t - quotient * newt
        r, newr = newr, r - quotient * newr
    end

    if r > 1 then return nil end
    if t < 0 then t = t + m end
    
    return t
end

-- must take three different prime numbers, I think
---This function generates a keypair, it returns @return privateKey a private key with a decrypt method
function lib.genKeypair(p,q,e)
    local m = p*q;
    local totient = lib.helpers.totient(m);
    local d = lib.helpers.modInverse(e,totient);
    
    -- pub key
    local public_key = {};
    public_key.__index = public_key;
    public_key.e = e;
    public_key.m = m;
    public_key.encrypt = lib.encrypt;

    -- priv key
    local private_key = {};
    private_key.__index = private_key;
    private_key.e = d;
    private_key.m = m;
    private_key.decrypt = lib.decrypt;
    
    return public_key, private_key;
end

return lib;
