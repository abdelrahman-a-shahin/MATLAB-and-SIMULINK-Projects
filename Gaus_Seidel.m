function [x]= Gaus_Seidel(A,b,xold,TOL,Nmax)
n = length(b);
xnew = zeros(1,n);

for iters = 1:Nmax
    xnew(1) = (b(1)-sum(A(1,2:n).*xold(2:n)))/A(1,1);
    for i = 2:n-1
        xnew(i) = (b(i)-sum(A(i,1:i-1).*xnew(1:i-1))-...
            sum(A(i,i+1:n).*xold(i+1:n)))/A(i,i);
    end
    xnew(n) = (b(n)-sum(A(n,1:n-1).*xnew(1:n-1)))/A(n,n);

    Error = max(abs(xnew-xold));
    if (Error < TOL)
        x = xnew;
        return
    else
        xold = xnew;
    end
end
end