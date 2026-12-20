function shape(a, out,    k, parts, seen_r, seen_c, rows, cols) {
    rows = 0; cols = 0

    for (k in a) {
        split(k, parts, SUBSEP)

        if (!(parts[1] in seen_r)) {
            seen_r[parts[1]] = 1
            rows++
        }

        if (!(parts[2] in seen_c)) {
            seen_c[parts[2]] = 1
            cols++
        }
    }

    out[1] = rows
    out[2] = cols
}

function create_mat(str, mat) {
    nr = split(str, rows, ";")
    for (i = 1; i <= nr; i++) {
        nc = split(rows[i], col, " ")
        for (k = 1; k <= nc; k++)
            mat[i, k] = col[k] + 0
    }
}

function print_mat(A) {
    for (i = 1; i <= nr; i++) {
        for (j = 1; j <= nc; j++)
            printf "%d ", A[i, j]
        printf "\n"
    }
}

function mat_mul(a, b, c) {
    shape(a, sA)
    shape(b, sB)

    print "A:", sA[1], sA[2]
    print "B:", sB[1], sB[2]

    if (sA[2] != sB[1]) {
        printf "Error! shapes of matricies do not match."
        exit 1
    }

    for (i=1;i<=sA[1];i++)
    {
        for(j=1;j<=sB[2];j++) {
            sum=0
            for(k=1;k<=sA[2];k++) {
                sum+=a[i, k]*b[k, j]
            }
            printf "C[%d,%d] = %d\n", i, j, sum
            c[i,j]=sum
        }
    }

    
}

BEGIN {
    create_mat("4 7 2 9 1; 6 3 8 5 2; 1 9 4 7 6; 8 2 5 3 9; 7 6 1 4 8", A)
    create_mat("3 8 1 5 7; 9 2 6 4 1; 5 7 3 8 2; 1 4 9 6 3; 8 5 2 7 4", B)

    # split("3 8 1 5 7
    #        9 2 6 4 1
    #        5 7 3 8 2
    #        1 4 9 6 3
    #        8 5 2 7 4", B)
    mat_mul(A,B,C)
    shape(A, As)
    printf "Shape: %d %d\n", As[1], As[2]
    print_mat(C)
}
