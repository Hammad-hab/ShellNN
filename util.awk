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

function create_mat(str, Out,    nr, nc) {
    nr = split(str, rows, ")")
    for (i = 1; i <= nr; i++) {
        nc = split(rows[i], col, " ")
        for (k = 1; k <= nc; k++)
            Out[i, k] = col[k] + 0
    }
}

function print_mat(A,   sA) {
    shape(A, sA)
    nr=sA[1]
    nc=sA[2]
    if (nr == 1 || nc==1) {
        print "Warning: the provided array could be a vector, output could be unpredictable"
    }
    for (i = 1; i <= nr; i++) {
        for (j = 1; j <= nc; j++)
            printf "%d ", A[i, j]
        printf "\n"
    }
}

function print_vec(A) {
    for (i = 1; i <= length(A); i++) {
        printf "%d ", A[i]
    }
}

function mat_mul(a, b, Out,     sA, sB) {
    shape(a, sA)
    shape(b, sB)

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
            Out[i,j]=sum
        }
    }
}

function push_vec(V, value) {
    l = length(V)
    V[l+1]=value
}

function push_vecmat(V, value) {
    l = length(V)
    V[l+1, 1]=value
}

function flatten(A, Out,    sA, nr, nc) {
    shape(A, sA)
    for (i=1;i<=sA[1];i++) {
        for(j=1;j<=sA[2];j++) {
            val=A[i, j]
            push_vec(Out, val)
        }
    }
}

function transpose(A, Out,  sA) {
    shape(A, sA)
    for (i=1;i<=sA[1];i++) {
        for(j=1;j<=sA[2];j++) {
            val = A[i, j]
            Out[j, i]=val
        }
    }
}

function create_mat_zeros(sX, sY, Out) {
    # mat_exp=""
    for (i=1;i<=sX;i++) {
        for (j=1;j<=sY;j++) {
            # mat_exp += "0"
            # if (!((j+1) > sY)) {
            #     mat_exp += " "
            # }
            Out[i, j] = 0
        }
        # if (!((j+1) > sY)) {
        #     mat_exp += ")"
        # }
    }
    # print_mat(Out)
    # create_mat(mat_exp, Out)
}


function create_mat_ones(sX, sY, Out) {
    # mat_exp=""
    for (i=1;i<=sX;i++) {
        for (j=1;j<=sY;j++) {
            # mat_exp += "0"
            # if (!((j+1) > sY)) {
            #     mat_exp += " "
            # }
            Out[i, j] = 1
        }
        # if (!((j+1) > sY)) {
        #     mat_exp += ")"
        # }
    }
    # print_mat(Out)
    # create_mat(mat_exp, Out)
}

function max(a, b) {
    return a > b ? a : b
}
function min(a, b) {
    return a < b ? a : b
}
BEGIN {
    # create_mat("4 7 2 9 1\n6 3 8 5 2\n1 9 4 7 6\n8 2 5 3 9; 7 6 1 4 8", A)
    # create_mat("3 8 1 5 7; 9 2 6 4 1; 5 7 3 8 2; 1 4 9 6 3; 8 5 2 7 4", B)
    create_mat_zeros(5, 5, B)
    # print_mat(B)
    printf "\n"
}
