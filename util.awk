function shape(a, out,    k, parts, seen_r, seen_c, rows, cols) {
    rows = 0; cols = 0
    delete seen_r
    delete seen_c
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

function create_mat(str, Out, shape,   nr, nc, i, k) {
    nr = split(str, rows, ")")
    for (i = 1; i <= nr; i++) {
        nc = split(rows[i], col, " ")
        for (k = 1; k <= nc; k++)
            Out[i, k] = col[k]/255 + 0
    }
}

function print_mat(A,   nr, nc, sA, i, j) {
    shape(A, sA)
    nr=sA[1]
    nc=sA[2]
    # if (nr == 1 || nc==1) {
    #     print "Warning: the provided array could be a vector, output could be unpredictable" > "/dev/stderr"
    # }
    for (i = 1; i <= nr; i++) {
        for (j = 1; j <= nc; j++)
            printf "%.6f ", A[i, j]  > "/dev/stderr"
        printf "\n" > "/dev/stderr"
    }
}

function print_vec(A,    i) {
    for (i = 1; i <= length(A); i++) {
        printf "%.6f ", A[i]  > "/dev/stderr"
    }
    printf "\n\n\n" > "/dev/stderr"
}

function mat_mul(a, b, Out,     sA, sB, i, j, sum) {
    shape(a, sA)
    shape(b, sB)

    if (sA[2] != sB[1]) {
        printf "mat_mul: Error! shapes of matrices do not match.\n" \
               "A: %dx%d, B: %dx%d\n", sA[1], sA[2], sB[1], sB[2] \
               > "/dev/stderr"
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

function element_mul_mat2d(a, b, Out,     sA, sB, i, j) {
    shape(a, sA)
    shape(b, sB)

    if (sA[1] != sB[1] || sA[2] != sB[2]) {
        printf "element_mul_mat2d: Error! shapes of matrices do not match.\n" \
               "A: %dx%d, B: %dx%d\n", sA[1], sA[2], sB[1], sB[2] \
               > "/dev/stderr"
        exit 1
    }


    for (i=1;i<=sA[1];i++)
    {
        for(j=1;j<=sA[2];j++) {
            Out[i,j]=a[i, j]*b[i,j]
        }
    }
}

function mat_add(a, b, Out,     sA, sB, i, j) {
    shape(a, sA)
    shape(b, sB)

    if (sA[1] != sB[1] || sA[2] != sB[2]) {
        printf "mat_add: Error! shapes of matrices do not match." > "/dev/stderr"
        exit 1
    }

    for (i=1;i<=sA[1];i++)
    {
        for(j=1;j<=sA[2];j++) {
            Out[i,j] = a[i,j] + b[i,j]
        }
    }
}

function push_vec(V, value,     l) {
    l = length(V)
    V[l+1]=value
}

function push_vecmat(V, value) {
    l = length(V)
    V[l+1, 1]=value
}

function dump_keys(A, k) {
    for (k in A)
        print k > "/dev/stderr"
}

function flatten(A, Out,    sA, nr, nc, i, j, idx) {
    shape(A, sA)
    idx=1
    clear_array(Out)
    for (i=1;i<=sA[1];i++) {
        for(j=1;j<=sA[2];j++) {
            # push_vec(Out, val)
            Out[idx]=A[i, j]
            idx++
        }
    }
}

function transpose(A, Out,    sA, i, j) {
    shape(A, sA)
    for (i=1;i<=sA[1];i++) {
        for(j=1;j<=sA[2];j++) {
            Out[j, i]=A[i, j]
        }
    }
}

function vec_to_row(A, Out,    i) {
    for (i = 1; i <= length(A); i++)
        Out[1, i] = A[i]
}

function row_to_vec(A, Out,    sA, i) {
    shape(A, sA);
    for (i = 1; i <= sA[2]; i++)
        Out[i] = A[1, i]
}

function create_mat_zeros(sX, sY, Out,    i,  j) {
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


function create_mat_ones(sX, sY, Out,   i,  j) {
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

function relu(x) {
   return max(0, x)
}

function sigmoid(x) {
    return 1/(1+exp(-x))
}

function softmax(z, Out,    sz, sum, i, zi) {
    shape(z, sz)
    sum = 0

    for (i = 1; i <= sz[2]; i++) {
        zi = z[1, i]
        sum += exp(zi)
    }

    for (i = 1; i <= sz[2]; i++) {
        zi = z[1, i]
        Out[i] = exp(zi) / sum
    }
}


function relu_mat2d(A, Out,   sA,i,j) {
     shape(A, sA)
     for (i=1;i<=sA[1];i++) {
         for (j=1;j<=sA[2];j++) {
             Out[i,j] = relu(A[i,j])
         }
     }
}

function set_value(M, i, j, v) {
    M[i, j] = v
}

function load_from_csv(file, l1, l2, l3,    line,f,n) {
    while ((getline line < file) > 0) {
        split(line, f, ",")
        if (f[2] != "w" && f[2] != "b") continue    # skips the header
        if (f[1] == 1 && f[2] == "w") set_value(l1["weights"], f[3], f[4], f[5] + 0)
        if (f[1] == 1 && f[2] == "b") set_value(l1["biases"],  f[3], f[4], f[5] + 0)
        if (f[1] == 2 && f[2] == "w") set_value(l2["weights"], f[3], f[4], f[5] + 0)
        if (f[1] == 2 && f[2] == "b") set_value(l2["biases"],  f[3], f[4], f[5] + 0)
        if (f[1] == 3 && f[2] == "w") set_value(l3["weights"], f[3], f[4], f[5] + 0)
        if (f[1] == 3 && f[2] == "b") set_value(l3["biases"],  f[3], f[4], f[5] + 0)
        n++
    }
    close(file)
    return n + 0
}

function printShape(A,  sA) {
    shape(A, sA)
    printf "%d x %d\n", sA[1], sA[2] > "/dev/stderr"
}

function sigmoid_mat2d(A, Out,   sA,i,j) {
     shape(A, sA)
     for (i=1;i<=sA[1];i++) {
         for (j=1;j<=sA[2];j++) {
             Out[i,j] = sigmoid(A[1,j])
         }
     }
}


function pi() {
    return 3.14159265
}

function box_muller_norm(    u1, u2, R, theta, x) { # https://en.wikipedia.org/wiki/Box%E2%80%93Muller_transform
    u1=rand()
    u2=rand()
    R= sqrt(-2*log(u1)) # note to self: in awk log calculates using base e, not 10
    theta=2*pi()*u2
    x = R*cos(theta)
    y = R*sin(theta)

    return x
}

function kaiming_he(sX, sY, Out,    fan_in, standarddv, i, j, x) {
    fan_in = sX
    standarddv=sqrt(2/fan_in)

    for (i=1;i<=sX;i++) {
        for(j=1;j<=sY;j++) {
            x = box_muller_norm()
            Out[i, j] = x*standarddv
            # printf "x=%f, std=%f, weight=%f\n", x, standarddv, Out[i,j]
        }
    }
}

function clear_array(arr,    key) {
    for (key in arr)
        delete arr[key]
}

function cross_enthropy_loss(p) {
    # https://www.geeksforgeeks.org/machine-learning/what-is-cross-entropy-loss-function/
    # Note: the real formula of cross enthropy is summation(C, y(i,j) * log(pij)), but if the
    # input y(i,j) is one hot encoded, we can get L = -log(pij)
    return -log(p) # yay, super simple
}

function avg(arr,      i, N, sum) {
    N = length(arr)
    sum = 0
    for (i=1;i<=N;i++) {
        sum += arr[i]
    }
    return sum/N
}
