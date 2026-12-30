#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  set footnote(numbering: page-footnotes("①"))
  let blind = meta.is_blind
  let has(x) = x not in (none, "", [], ())
  let g(k) = {let v=meta.at(k,default:"");if v==none{""}else{v}}
  let p(k) = if blind {""} else {g(k)}
  let s(k) = {let v=slots.at(k,default:[]);if v==none{[]}else{v}}
  let people = if blind {()} else {meta.authors.map(a=>a.name)}
  let academic = g("degree_type") != "professional"; let scheme = g("heading_scheme") != "item"
  let book = [上海政法学院硕士学位论文]
  let title-cn = if has(g("subtitle")) {[#meta.title#linebreak()——#g("subtitle")]} else {meta.title}
  let sheet = (paper:"a4",margin:(top:30mm,bottom:25mm,x:26mm))
  let next()=pagebreak(weak:true); let pt(n, x, f: zh-serif, w:"regular") = text(x,size:n,font:f,weight:w,top-edge:n,bottom-edge:0pt)
  let cent(n,x,f:zh-sans,w:"bold")=align(center, {
    set par(first-line-indent:0pt,leading:4.5pt,spacing:4.5pt,justify:false)
    pt(n,x,f:f,w:w)
  })
  let num(x)=numbering("一",x)
  let field(v,w:94mm,n:16pt,f:zh-fangsong)=block(width:w, above:0pt, below:0pt, stroke:(bottom:.44pt), inset:(bottom:3pt), {
    set par(first-line-indent:0pt,leading:4pt,spacing:4pt,justify:false)
    align(center,pt(n,if has(v){v}else{h(1pt)},f:f))
  })
  let cover-row(k,v,f:zh-fangsong,n:16pt)=(
    align(left+bottom,pt(16pt,k,f:zh-serif)),
    align(bottom,field(v,f:f,n:n)),
  )
  let cover = context {
    set par(first-line-indent:0pt,justify:false)
    let author=people.join("、");let adviser=p("advisor").split("\n").map(y=>[ #y ]).join(linebreak())
    let info(gap)=align(center,grid(columns:(82pt,94mm),row-gutter:gap,column-gutter:3pt,
      ..cover-row([论文题目：],title-cn,f:zh-sans,n:18pt),[],field([],n:13pt),
      ..cover-row([学　　院：],g("school")),
      ..cover-row([学　　科：],g("discipline")),
      ..cover-row(if academic{[研究方向：]}else{[专硕类别：]},g("track_detail")),
      ..cover-row([姓　　名：],author),
      ..cover-row([指导教师：],adviser),
      ..cover-row([完成日期：],g("completion_date"),f:zh-serif)))
    let long=measure(info(12pt),width:448pt).height > 286pt
    align(right,block(width:211pt,grid(columns:(95pt,116pt),
      align:right+bottom,row-gutter:7pt,
      pt(16pt,[学校代码：]),field(g("school_code"),w:116pt),
      pt(16pt,[学　　号：]),field(p("student_id"),w:116pt),
    )))
    v(if long{12pt}else{27pt})
    align(center,grid(columns:(90.2pt,274pt),column-gutter:14pt,align:center+horizon,
      image("seal.png",width:90.2pt),image("wordmark.png",width:274pt)))
    v(if long{18pt}else{37pt})
    cent(48pt,[硕士学位论文],f:zh-sans,w:"regular")
    v(if long{12pt}else{21pt})
    cent(24pt,if academic{[（学术学位）]}else{[（专业学位）]})
    v(if long{24pt}else{56pt})
    info(if long{6pt}else{12pt})
  }
  set document(title:meta.title,author:people)
  set text(font:zh-serif,lang:"zh",size:12pt,top-edge:12pt,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:8pt,spacing:8pt,justify:true)
  page(..sheet,header:none,footer:none,numbering:none,background:align(center+bottom,image("campus-gray.png",width:624pt)),cover)
  let tag(c) = [#metadata(c)<shupl-running-title>]
  let current() = {
    let q=query(<shupl-running-title>).filter(m=>m.location().page()<=here().page())
    q.last(default:none)
  }
  let hdr(which) = context {
    let at=query(which).first(default:none); let n=if at==none{1}else{here().page() - at.location().page() + 1}
    let mark=current()
    let h=if calc.even(n) {book} else if mark != none {mark.value} else {[]}
    if h != [] {
      cent(10.5pt,h,f:zh-serif,w:"regular")
      v(2pt)
      line(length:100%,stroke:.75pt)
    }
  }
  let foot(pattern)=context cent(10.5pt,counter(page).display(pattern),f:latin-serif,w:"regular")
  let packet(heading-text,c,en:false)={
    tag(heading-text)
    v(24pt)
    if not en or has(g("title_en")){
      cent(18pt,if en{upper(g("title_en"))}else{title-cn},f:if en{latin-serif}else{zh-sans})
      v(18pt)
    }
    v(if en{8pt}else{24pt})
    cent(if en{18pt}else{15pt},heading-text,f:if en{latin-serif}else{zh-sans})
    v(if en{6pt}else{18pt})
    {
      set text(font:if en{latin-serif}else{zh-serif},lang:if en{"en"}else{"zh"},size:14pt,top-edge:14pt,bottom-edge:0pt)
      set par(leading:6pt,spacing:6pt)
      show figure.where(kind: image): set figure(alt:if en {"Figure omitted from the abstract."} else {"摘要中的图未排入。"})
      show figure.where(kind: table): set figure(alt:if en {"Table omitted from the abstract."} else {"摘要中的表未排入。"})
      show figure.where(kind: image): _ => block(width:100%,above:4pt,below:4pt,if en {[Figure omitted from the abstract in this format. Move it to the main text.]} else {[此版式摘要不排图，请移至正文。]})
      show figure.where(kind: table): _ => block(width:100%,above:4pt,below:4pt,if en {[Table omitted from the abstract in this format. Move it to the main text.]} else {[此版式摘要不排表，请移至正文。]})
      let omitted-raw-table=label("oni-abstract-raw-table-"+if en {"en"} else {"zh"})
      show table: _ => [#metadata(none)#omitted-raw-table]
      show image: _ => block(width:100%,above:4pt,below:4pt,if en {[Figure omitted from the abstract in this format. Move it to the main text.]} else {[此版式摘要不排图，请移至正文。]});
      c
      context if query(omitted-raw-table).len()>0 {
        block(width:100%,above:4pt,below:4pt,if en {[Uncaptioned table omitted from the abstract in this format. Move it to the main text.]} else {[此版式摘要不排无题表，请移至正文。]})
      }
      let kw=meta.at(if en{"keywords_en_list"}else{"keywords_list"},default:())
      if kw.len()>0 {
        v(1fr)
        set par(first-line-indent:0pt,justify:false,leading:6pt,spacing:6pt)
        pt(if en{15pt}else{14pt},if en{[KEY WORDS：]}else{[关键词：]},f:if en{latin-serif}else{zh-sans},w:"bold")
        pt(14pt,if en{kw.map(k=>if k.len()>0{(if k.len()>0 {upper(k.clusters().first())+k.clusters().slice(1).join()} else {k})}else{k}).join("; ")}else{kw.join("；")},f:if en{latin-serif}else{zh-serif},w:if en{"regular"}else{"bold"})
      }
    }
  }
  {
    set page(..sheet,header:hdr(<shupl-front-start>),header-ascent:4.5mm,footer:foot("I"),footer-descent:5mm)
    counter(page).update(1); [#metadata(none)<shupl-front-start>]
    if has(s("abstract")) {
      if has(p("funding")) {
        packet([摘　要],{
          s("abstract")
          footnote(numbering:_=>[],[本研究得到#g("funding")资助。])
          counter(footnote).update(0)
        })
      }else{packet([摘　要],s("abstract"))}
      next()
    }
    if has(s("abstract-en")) {packet([ABSTRACT],s("abstract-en"),en:true);next()}
    tag([目　录])
    v(24pt);cent(18pt,[目　录]);v(32pt)
    {
      show outline.entry: it=>{
        let l=it.level
        let f=if l==1 {zh-sans}else{zh-serif}
        let n=if l==1{14pt}else{12pt}
        block(width:100%,above:if l==1{6pt}else{0pt},below:if l==1{6pt}else{0pt},{
          set text(font:f,size:n,weight:if l==1{"bold"}else{"regular"},top-edge:n,bottom-edge:0pt)
          set par(first-line-indent:0pt,leading:20pt - n,spacing:20pt - n,justify:false)
          link(it.element.location(),it.indented(it.prefix(),[#it.body() #box(width:1fr,it.fill) #context numbering("1",..counter(page).at(it.element.location()))]))
        })
      }
      outline(title:none,depth:3,indent:12pt)
    }
    if has(s("symbols")){
      next();tag([主要符号对照表]);v(24pt);cent(18pt,[主要符号对照表]);v(24pt)
      s("symbols")
    }
  }
  next()
  set page(..sheet,header:hdr(<shupl-body-start>),header-ascent:4.5mm,footer:foot("1"),footer-descent:5mm)
  counter(page).update(1); counter(heading).update(0); [#metadata(none)<shupl-body-start>]
  let head(l,c,centered)={
    let n=(18pt,15pt,14pt,12pt).at(l - 1,default:12pt)
    let a=(24pt,18pt,12pt,6pt).at(l - 1,default:6pt)
    let b=(24pt,18pt,6pt,6pt).at(l - 1,default:6pt)
    block(width:100%,above:a,below:b,sticky:true,{
      set par(first-line-indent:0pt,leading:n/2,spacing:n/2,justify:false)
      let bits=pt(n,c,f:zh-sans,w:"bold")
      if centered{align(center,bits)}else{if l==2 and not scheme{pad(left:2em,bits)}else{bits}}
    })
  }
  let chap=counter("shupl-chapter"); let monograph-first=state("shupl-first-body-heading",true)
  let enter()={
    counter(figure.where(kind:image)).update(0)
    counter(figure.where(kind:table)).update(0)
    counter(math.equation).update(0)
  }
  let section-label(..rr)={
    let ns=rr.pos()
    let n=ns.last(); let l=ns.len()
    if l==1{[第#num(n)章]}
    else if l==2 and scheme{[第#num(n)节]}
    else if (l==3 and scheme) or (l==2 and not scheme){[#num(n)、]}
    else if (l==4 and scheme) or (l==3 and not scheme){[（#num(n)）]}
    else{[#n.]}
  }

  set heading(numbering:section-label)
  show heading: it => context {
    let l=it.level
    let n=if it.numbering==none {[]} else {numbering(it.numbering,..counter(heading).at(it.location()))}
    let line=if n==[]{it.body}else{[#n#h(1em)#it.body]}
    if l==1{
      next(); tag(line); v(24pt)
      if monograph-first.get(){cent(18pt,title-cn);v(14pt);monograph-first.update(false)}
      if it.numbering!=none{chap.step();enter()}
    }
    head(l,line,l==1 or (l==2 and scheme))
  }
  let f-number(n)=numbering("1.1",calc.max(1,chap.get().first()),n)
  set math.equation(numbering:n=>[(#f-number(n))],number-align:right+horizon)
  set figure(gap:6pt)
  set figure.caption(separator:h(1em))
  show figure.where(kind:image):set figure(supplement:[图],numbering:f-number)
  show figure.where(kind:image):it=>{
    if it.placement==none{set block(above:12pt, below:12pt);it}
    else{set place(clearance:12pt);it}
  }
  show figure.where(kind:table):set figure(supplement:[表],numbering:f-number)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:table):set block(above:12pt,below:6pt,breakable:true)
  show figure.caption:set align(center)
  show figure.caption:set text(font:zh-serif,size:10.5pt,top-edge:10.5pt,bottom-edge:0pt)
  show figure.caption:set par(first-line-indent:0pt,leading:3pt,spacing:3pt,justify:false)
  show footnote.entry:set text(font:zh-serif,size:9pt,top-edge:9pt,bottom-edge:0pt)
  show footnote.entry:set par(leading:3pt,spacing:3pt,first-line-indent:0pt,hanging-indent:1.5em,justify:true)
  show table:set text(font:zh-serif,size:9pt,top-edge:9pt,bottom-edge:0pt)
  set table(inset:(x:3pt,y:3pt),align:center,stroke:none)
  show table:t=>context{
    let children=t.children
    let h=children.first(default:none)
    if h==none or h.func()!=table.header or children.any(x=>x.func()==table.hline){t}else{
      let pos=here().position()
      let cont=context {
        if here().page()>pos.page{
          let q=query(figure.where(kind:table)).filter(e=>{
            let w=e.location().position()
            w.page < pos.page or (w.page==pos.page and w.y<=pos.y)
          }).last(default:none)
          if q!=none{
            let ch=calc.max(1,chap.at(q.location()).first())
            let nn=counter(figure.where(kind:table)).at(q.location()).first()
            cent(10.5pt,([续表 #numbering("1.1",ch,nn)] + if q.caption != none { box(width:1em) + q.caption.body } else { [] }),f:zh-serif,w:"regular")
            v(6pt,weak:false)
          }
        }
      }
      let args=t.fields();let cs=args.remove("children")
      table(..args,table.header(table.cell(colspan:t.columns.len(),inset:0pt,cont),table.hline(stroke:.8pt),..h.children,table.hline(stroke:.5pt),repeat:true),..cs.slice(1),table.hline(stroke:.8pt))
    }
  }
  let is-major(x)=x.func()==heading and x.depth==1; let nodes(x)=if x.func()==[].func(){x.children}else{(x,)}
  let contents=nodes(s("body"))
  if not contents.any(is-major) {if has(s("body")){tag([正文]);v(24pt);cent(18pt,title-cn);v(14pt)};monograph-first.update(false)}
  let easy=( [导言], [引言], [绪论], [前言], [序言] )
  let shape(x,n,numbered:true)=heading(depth:x.depth,numbering:if numbered{(..args)=>n}else{none},outlined:x.at("outlined",default:true),x.body)
  let c1=0; let c2=0; let c3=0; let c4=0; let c5=0; let intro=false
  for x in contents {
    if x.func()!=heading{x}
    else{
      let l=x.depth
      let item=if l==1{
        intro=x.body in easy
        if not intro {c1+=1}
        c2=0;c3=0;c4=0;c5=0
        if intro {shape(x,[],numbered:false)}
        else {shape(x,section-label(c1))}
      }else if l==2{
        c2+=1;c3=0;c4=0;c5=0
        shape(x,if intro{[#num(c2)、]}else{section-label(c1,c2)})
      }else if l==3{
        c3+=1;c4=0;c5=0
        shape(x,if intro{[（#num(c3)）]}else{section-label(c1,c2,c3)})
      }else if l==4{
        c4+=1;c5=0
        shape(x,if intro{[#c4.]}else{section-label(c1,c2,c3,c4)})
      }else{
        c5+=1;shape(x,[（#c5）])
      }
      let name=x.at("label",default:none)
      if name==none{item}else{[#item#name]}
    }
  }
  let heading-tail(k)=heading(level:1,numbering:none,outlined:true,k)
  if has(s("bibliography")){
    heading-tail([参考文献])
    set par(justify:false); render-bib(s("bibliography"),size:12pt,leading:8pt,entry-spacing:8pt)
  }
  if has(s("appendix")){
    let items=nodes(s("appendix"));let first=items.position(is-major)
    if first!=none and first>0{let intro=items.slice(0,first);let anchor=if intro.len()>0 and repr(intro.last().func())=="context"{(intro.pop(),)}else{()};items=anchor+(items.at(first),)+intro+items.slice(first+1)}
    let sections=items.any(is-major)
    let i=0
    if not sections{heading-tail([附录 A]);enter();i=1}
    for item in items{
      if is-major(item) {
        i+=1
        let titled=heading-tail([附录 #numbering("A",i)#h(1em)#text(size:0pt)[ ]#item.body])
        let label-id=item.at("label",default:none)
        if label-id==none{titled}else{[#titled#label-id]}
        enter()
      }else{
        let cc=calc.max(1,i)
        let ann(n)=numbering("A.1",cc,n)
        set math.equation(numbering:n=>[(#ann(n))])
        show figure.where(kind:image):set figure(numbering:ann)
        show figure.where(kind:table):set figure(numbering:ann)
        if item.func()==heading{set heading(numbering:none,outlined:false,bookmarked:false);show heading: h=>head(calc.max(2,h.depth),h.body,false);item}else{item}
      }
    }
  }
  if not blind and has(s("publications")){heading-tail([在读期间发表的学术论文与研究成果]);s("publications")}
  if not blind and has(s("acknowledgements")){heading-tail([后记或致谢]);s("acknowledgements")}
  next()
  set page(..sheet,header:hdr(<shupl-body-start>),header-ascent:4.5mm,footer:none,numbering:none)
  heading(level:1,numbering:none,outlined:true)[论文独创性声明]
  set par(first-line-indent:(amount:2em,all:true),justify:true,leading:8pt,spacing:8pt)
  [所呈交的学位论文是我个人在导师指导下进行的研究工作及取得的研究成果。论文中除了特别加以标注和致谢的地方外，不包含其他人或其它机构已经发表或撰写过的研究成果。其他研究者对本研究的启发和所做的贡献均已在论文中作了明确的声明并表示了谢意。]
  v(28pt); align(center,[作者签名：　　　　　　　　日期：　　　　　　]); v(38pt)
  head(1,[论文使用授权声明],true)
  [本人完全了解上海政法学院有关保留、使用学位论文的规定，即：学校有权保留送交论文的复印件，允许论文被查阅和借阅并制作光盘，学校可以公布论文的全部或部分内容并编入有关数据库进行检索，可以采用影印、缩印或其它复制手段保存论文，学校同时有权将本学位论文加入全国优秀博硕士学位论文共建单位数据库。保密的论文在解密后遵守此规定。]
  v(29pt); align(center,[作者签名：　　　　　　导师签名：　　　　　　日期：　　　　])
}
