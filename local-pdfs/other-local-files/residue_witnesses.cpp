// Compile with: c++ -std=c++20 -O3 residue_witnesses.cpp -o residue_witnesses
// Output columns give exact first-witness maxima and the resulting edge bounds.
#include <algorithm>
#include <bit>
#include <cstdint>
#include <iostream>
#include <stdexcept>
#include <vector>

using Word = std::uint64_t;

std::vector<std::uint8_t> odd_prime_bits(int limit) {
    std::vector<bool> prime(limit + 1, true);
    for (int p = 2; p <= limit / p; ++p) {
        if (prime[p]) {
            for (int j = p * p; j <= limit; j += p) {
                prime[j] = false;
            }
        }
    }
    std::vector<std::uint8_t> bits;
    for (int p = 3; p <= limit; p += 2) {
        if (prime[p]) {
            bits.push_back(((p - 1) / 2) % 2);
        }
    }
    return bits;
}

struct Witness {
    int end = -1;
    int depth = -1;
    int residue = -1;
};

// Compute d_b(e) directly from the odd binomial coefficients in Pascal row b.
int submask_parity(const std::vector<std::uint8_t>& bits, int b, int e) {
    int parity = 0;
    for (int a = b; ; a = (a - 1) & b) {
        parity ^= bits[e - a];
        if (a == 0) {
            return parity;
        }
    }
}

Witness certify(const std::vector<std::uint8_t>& bits, int q) {
    // Bit k in word r holds the endpoint e = k*q + r.
    const int count = std::min(static_cast<int>(bits.size()), 64*q);
    std::vector<Word> row(q), in_range(q);
    for (int e = 0; e < count; ++e) {
        const Word slot = Word{1} << (e / q);
        in_range[e % q] |= slot;
        if (bits[e]) {
            row[e % q] |= slot;
        }
    }

    Witness latest;
    for (int b = 0; b < q; ++b) {
        for (int r = 0; r < q; ++r) {
            Word eligible = row[r] & in_range[r];
            if (r < b) {
                eligible &= ~Word{1};  // The first possible endpoint is too early.
            }
            if (!eligible) {
                throw std::runtime_error("A depth and endpoint residue lack a witness.");
            }
            const int e = std::countr_zero(eligible) * q + r;
            if (e > latest.end) {
                latest = {e, b, r};
            }
        }

        // d_(b+1)(e) = d_b(e) XOR d_b(e-1), with a carry between blocks.
        const Word previous_block = row.back() << 1;
        for (int r = q-1; r > 0; --r) {
            row[r] ^= row[r-1];
        }
        row[0] ^= previous_block;
    }

    // Independent direct evaluation at the slowest pair and its earlier candidates.
    for (int e = latest.residue; e <= latest.end; e += q) {
        if (e >= latest.depth && submask_parity(bits, latest.depth, e) != (e == latest.end)) {
            throw std::runtime_error("The direct Pascal check disagrees.");
        }
    }
    return latest;
}

int main() {
    const auto bits = odd_prime_bits(35874929);
    if (bits.size() != 2197082) {
        throw std::runtime_error("Prime index check failed.");
    }
    std::cout << "Q,last_witness_endpoint,witness_depth,endpoint_residue,all_edges_from_J\n";
    for (int q = 4; q <= 65536; q *= 2) {
        const auto w = certify(bits, q);
        const int cutoff = std::max(0, w.end - q + 1);
        std::cout << q << ',' << w.end << ',' << w.depth << ',' << w.residue
                  << ',' << cutoff << '\n';
    }
}
