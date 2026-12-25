#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  let g(k)=meta.at(k,default:"")
  let s(k)=slots.at(k,default:none)
  let filled(k)=s(k) not in (none,[])
  let names=if meta.is_blind{()}else{meta.authors.map(a=>a.name)}
  let cn=zh-serif
  let sans=zh-sans
  let fang=zh-fangsong
  let lat=latin-serif
  let sheet=(paper:"a4",margin:30mm)
  let bare(body,m:30mm)=page(paper:"a4",margin:m,header:none,footer:none,numbering:none,body)
  let next()=pagebreak(weak:true)
  let center-text(body,size:16pt,font:sans)=align(center,block(width:100%,{
    set par(first-line-indent:0pt,spacing:0pt,leading:4pt,justify:false)
    text(body,font:font,size:size)
  }))
  let spaced(n)=if n.len()>0 and n.len()<=4{n.clusters().join("　")}else{n}
  let form(rows)=align(center,block(width:122mm,grid(columns:(6.5em,1fr),column-gutter:8pt,row-gutter:14pt,align:(right+top,left+top),..rows.map(((key,value))=>([#key：],value)).flatten())))
  let cont=(p,last)=>if p>0{context{
    let tab=query(selector(figure.where(kind:table)).before(here())).last(default:none)
    if tab!=none and tab.caption!=none {
      let n=numbering(tab.numbering,..tab.counter.at(tab.location()))
      align(center,block(width:100%,{
        set text(font:cn,size:11pt)
        set par(first-line-indent:0pt,justify:false)
        [表 #n（续）#h(1em)#tab.caption.body]
        v(6pt)
      }))
    }else{[（续）]}
  }}
  show:oni-academic-defaults.with(continued:cont)
  show:oni-figures.with(translated:(image:[Fig],table:[Table]),layout:p=>{
    if p.above{p.words;p.captions;p.body}else{p.body;p.captions}
    if p.note!=none{
      block(above:6pt,below:12pt,width:100%,align(left,text(p.note,font:cn,size:11pt)))
    }
    p.footnotes
  })
  set document(title:meta.title,author:names)
  set text(font:cn,size:12pt,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:8pt,spacing:8pt,justify:true)
  if not meta.is_blind{
    bare({
      set par(first-line-indent:0pt,justify:false)
      v(7mm)
      align(center,image("school-mark.png",width:69.4mm,alt:"清华大学"))
      v(5mm)
      center-text([#text(tracking:8pt,weight:"bold")[综合论文训练]],size:36pt)
      v(10mm)
      center-text(meta.title,size:26pt)
      v(1fr)
      set text(font:fang,size:16pt)
      form((
        ([系　　别],g("department")),
        ([专　　业],g("major")),
        ([姓　　名],spaced(names.first(default:""))),
        ([指导教师],g("supervisor")),
        ..(if g("co_supervisor")!=""{(([副指导教师],g("co_supervisor")),)}else{()}),
        ..(if g("joint_supervisor")!=""{(([联合指导教师],g("joint_supervisor")),)}else{()})
      ))
      v(1fr)
      center-text(g("date"),size:16pt,font:cn)
      v(16mm)
    },m:(left:32mm,right:30mm,top:38mm,bottom:32mm))
    bare({
      v(13mm)
      center-text([关于论文使用授权的说明],size:22pt)
      v(14mm)
      set text(size:14pt)
      set par(leading:12pt,spacing:12pt)
      if filled("authorization"){s("authorization")}
      else{[本人完全了解清华大学有关保留、使用综合论文训练论文的规定，即：学校有权保留论文的复印件，允许论文被查阅和借阅；学校可以公布论文的全部或部分内容，可以采用影印、缩印或其他复制手段保存论文。]}
      v(25mm)
      set text(size:12pt)
      set par(first-line-indent:0pt,justify:false)
      align(center,grid(columns:(1fr,1fr),row-gutter:18pt,align:left,[作者签名：],[导师签名：],[日　　期：],[日　　期：]))
    })
  }
  let folio=kind=>context align(center,text(numbering(kind,counter(page).get().first()),font:lat,size:10.5pt))
  let h1=(t,listed:false)=>heading(t,level:1,numbering:none,outlined:listed)
  let headstyle(it)={
    let size=(16pt,14pt,13pt,12pt).at(it.level - 1,default:12pt)
    set text(font:sans,size:size,weight:"regular")
    set par(first-line-indent:0pt,justify:false,leading:20pt - size,spacing:0pt)
    if it.level==1{v(24pt,weak:false)}
    block(width:100%,sticky:true,above:if it.level==1{0pt}else if it.level==2{24pt}else{12pt},below:if it.level==1{18pt}else{6pt},
      align(if it.level==1{center}else{left},it))
  }
  show heading.where(level:1):set align(center)
  show heading:headstyle
  show outline.entry:it=>{
    set text(font:if it.level==1{sans}else{cn},size:12pt)
    set par(first-line-indent:0pt,leading:8pt,spacing:8pt)
    it
  }
  let front-heading(name)=h1(name)
  set page(..sheet,header:none,footer:folio("I"),footer-descent:12mm,numbering:none)
  counter(page).update(1)
  if filled("abstract"){
    front-heading([摘　要])
    s("abstract")
    if meta.keywords_list.len()>0{
      v(8pt)
      block({set par(first-line-indent:0pt);text([关键词：],font:sans);meta.keywords_list.join("；")})
    }
    next()
  }
  if filled("abstract-en"){
    front-heading([Abstract])
    set text(font:lat,lang:"en")
    s("abstract-en")
    if meta.keywords_en_list.len()>0{
      v(8pt)
      block({set par(first-line-indent:0pt);text([Keywords: ],font:sans);meta.keywords_en_list.join("; ")})
    }
    next()
  }
  let nodes=slots.body.at("children",default:(slots.body,)).filter(x=>x!=none)
  let any-heading=nodes.any(x=>x.func()==heading)
  if any-heading{
    front-heading([目　录])
    outline(title:none,depth:3,indent:1em)
    next()
  }
  if g("lists")==true{
    context if query(figure.where(kind:image)).any(x=>x.caption!=none){
      front-heading([插图清单])
      outline(title:none,target:figure.where(kind:image),indent:0pt)
      next()
    }
    context if query(figure.where(kind:table)).any(x=>x.caption!=none){
      front-heading([附表清单])
      outline(title:none,target:figure.where(kind:table),indent:0pt)
      next()
    }
  }
  if filled("symbols"){
    front-heading([符号和缩略语说明])
    s("symbols")
    next()
  }
  if g("print_duplex")==true{pagebreak(to:"odd",weak:true)}
  set page(..sheet,header:none,footer:folio("1"),footer-descent:12mm,numbering:none)
  counter(page).update(1)
  counter(heading).update(0)
  set figure.caption(separator:h(1em))
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.caption:set text(font:cn,size:11pt)
  show figure.caption:set align(center)
  show figure.caption:set par(first-line-indent:0pt,justify:false,leading:3pt,spacing:0pt)
  show figure.where(kind:table):set figure(gap:6pt)
  show figure.where(kind:image):set figure(gap:6pt)
  show figure.where(kind:table):set block(above:12pt,below:6pt)
  show figure.where(kind:image):set block(above:6pt,below:12pt)
  show table:set text(font:cn,size:11pt)
  show table:set par(first-line-indent:0pt,leading:3pt,spacing:0pt)
  set table(inset:(x:4pt,y:3pt),align:center+horizon,stroke:(_,y)=>if y==0{(top:1.5pt,bottom:1pt)})
  set math.equation(supplement:[式],number-align:right)
  show math.equation.where(block:true):set block(above:6pt,below:6pt)
  let note-mark(n)=context{
    let all-notes=query(footnote)
    let anchor=all-notes.find(f=>counter(footnote).at(f.location()).first()==n)
    let anchor-page=if anchor==none{here().page()}else{anchor.location().page()}
    let same=all-notes.filter(f=>f.location().page()==anchor-page)
    let k=same.position(f=>counter(footnote).at(f.location()).first()==n)
    numbering("①",if k==none{n}else{k+1})
  }
  set footnote(numbering:note-mark)
  set footnote.entry(indent:0pt)
  show footnote.entry:set text(font:cn,size:9pt)
  show footnote.entry:it=>context{
    let l=it.note.location()
    set text(font:cn,size:9pt)
    set par(first-line-indent:0pt,hanging-indent:13.5pt,leading:3pt,spacing:0pt)
    [#link(l,note-mark(counter(footnote).at(l).first()))#h(.5em)#it.note.body]
  }
  let reset-figures()={
    counter(figure.where(kind:image)).update(0)
    counter(figure.where(kind:table)).update(0)
    counter(math.equation).update(0)
  }
  let chapters(body,appendix:false)={
    set heading(numbering:(..ns)=>{
      let n=ns.pos()
      if appendix{if n.len()==1{[附录 #numbering("A",n.first())]}else{numbering("A.1",..n)}}
      else if n.len()==1{[第 #n.first() 章]}else{numbering("1.1",..n)}
    })
    let num(n)=if appendix{numbering("A.1",counter(heading).get().first(),n)}else{numbering("1.1",counter(heading).get().first(),n)}
    show figure.where(kind:image):set figure(supplement:[图],numbering:num)
    show figure.where(kind:table):set figure(supplement:[表],numbering:num)
    set math.equation(numbering:n=>[(#num(n))])
    let kids=body.at("children",default:(body,)).filter(x=>x!=none)
    let started=false
    for x in kids{
      if x.func()==heading and x.at("depth",default:1)==1{
        if started{next()}
        reset-figures()
        started=true
      }
      x
    }
  }
  chapters(slots.body)
  if filled("bibliography"){
    next()
    h1([参考文献],listed:true)
    render-bib(slots.bibliography,size:11pt,leading:5pt,entry-spacing:3pt)
  }
  if filled("appendix"){
    next()
    counter(heading).update(0)
    chapters(s("appendix"),appendix:true)
  }
  if not meta.is_blind{
    if filled("acknowledgements"){
      next()
      h1([致　谢],listed:true)
      s("acknowledgements")
    }
    next()
    h1([声　明],listed:true)
    if filled("declaration"){s("declaration")}
    else{[本人郑重声明：所呈交的综合论文训练论文，是本人在导师指导下，独立进行研究工作所取得的成果。尽我所知，除文中已经注明引用的内容外，本论文的研究成果不包含任何他人享有著作权的内容。对本论文所涉及的研究工作做出贡献的其他个人和集体，均已在文中以明确方式标明。]}
    v(24pt)
    align(right,[签　名：#box(width:6em,stroke:(bottom:.5pt))[ ]　日　期：#box(width:6em,stroke:(bottom:.5pt))[ ]])
    if filled("achievements"){
      next()
      h1([在学期间参加课题的研究成果],listed:true)
      s("achievements")
    }
  }
}
