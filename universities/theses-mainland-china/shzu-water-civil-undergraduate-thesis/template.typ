#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  let g(k)=meta.at(k,default:"")
  let has(k)=k in slots
  let people=if meta.is_blind{()}else{meta.authors.map(p=>p.name)}
  let cn=latin-serif+zh-serif
  let sans=zh-sans+latin-serif
  let sheet=(paper:"a4",margin:(left:25mm,right:25mm,top:30mm,bottom:25mm))
  let next()=pagebreak(weak:true)
  let centered(t,n,f:sans,w:"bold")=align(center,block(width:100%,{
    set par(first-line-indent:0pt,spacing:0pt,leading:5pt,justify:false)
    text(t,font:f,size:n,weight:w,top-edge:1em,bottom-edge:0pt)
  }))
  let side(c)=page(..sheet,header:none,footer:none,numbering:none,c)
  show:oni-academic-defaults
  set document(title:meta.title,author:people)
  set text(font:cn,size:12pt,top-edge:12pt,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),justify:true,spacing:3pt,leading:2.4pt)
  side({
    set par(first-line-indent:0pt,justify:false,spacing:0pt,leading:5pt)
    set text(font:cn,size:16pt,top-edge:16pt,bottom-edge:0pt)
    v(53pt);centered([石河子大学],26pt,f:zh-serif);v(15pt)
    centered(text(tracking:2.5pt,[本科毕业论文（设计）]),25pt)
    v(9pt);align(center,image("badge.jpg",alt:"石河子大学校徽",width:61pt))
    v(8pt);centered(meta.title,22pt)
    if g("subtitle")!=""{v(4pt);centered(g("subtitle"),22pt)}
    v(.79fr)
    let field(t)=block(width:100%,inset:(bottom:4pt),stroke:(bottom:.5pt),align(center,t))
    let rows=(
      ([学 生 姓 名：],people.join("、")),([学　　 号：],g("student_id")),
      ([学　　 院：],g("college")),([专　　 业：],g("major")),
      ([年　　 级：],g("grade")),([指 导 教 师：],g("advisor")),
    )
    align(center,grid(columns:(119pt,184pt),row-gutter:15pt,align:left+top,..rows.map(((k,t))=>(text(k,font:sans),field(t))).flatten()))
    v(.75fr);centered([中国·新疆·石河子],16pt,w:"regular");v(27pt)
    centered(g("date"),16pt,f:cn,w:"regular");v(18pt)
  })
  side([])
  let folio(l)={
    let p=l.page()
    let b=query(<shzu-body>).at(0,default:none)
    let f=query(<shzu-front>).at(0,default:none)
    if b!=none and p>=b.location().page(){numbering("1",p - b.location().page() + 1)}
    else if f!=none and p>=f.location().page(){numbering("I",p - f.location().page() + 1)}
    else{""}
  }
  set page(..sheet,header-ascent:7mm,footer-descent:10mm,numbering:none,header:context{
    let b=query(<shzu-body>).at(0,default:none)
    if b!=none and here().page()>=b.location().page(){
      centered(meta.title,9pt,w:"regular");v(3pt);line(length:100%,stroke:.5pt)
    }
  },footer:context{
    let n=folio(here())
    if n!=""{centered(n,9pt,w:"regular")}
  })
  [#metadata(none)<shzu-front>]
  let chap(..ns)={let a=ns.pos();if a.len()==1{[第#numbering("一",a.first())章]}else{numbering("1.1",..a)}}
  let ap(..ns)={let a=ns.pos();if a.len()==1{[附录 #numbering("A",a.first()) ]}else{numbering("A.1",..a)}}
  set heading(numbering:chap)
  show heading:it=>{
    let i=it.level
    block(width:100%,sticky:true,above:if i==1{9pt}else{6pt},below:if i==1{6pt}else{3pt},{
      [#metadata(it.location())<shzu-tocdest>]
      if i==1{centered(it,16pt)}
      else{
        set par(first-line-indent:0pt,spacing:0pt,leading:4pt,justify:false)
        text(it,font:sans,size:(16pt,14pt,12pt).at(i - 1,default:12pt),weight:"bold")
      }
    })
  }
  show outline.entry:it=>context {
    let b=it.element.location();let a=query(<shzu-tocdest>).find(x=>x.value==b)
    let dest=if a==none{b}else{a.location()}
    let n=it.level;let p=it.prefix()
    set text(font:cn,size:12pt)
    set par(first-line-indent:0pt,spacing:3pt,leading:3pt,justify:false)
    link(dest,block(width:100%,inset:(left:(n - 1)*1em),[
      #if p!=none{[#p#h(.6em)]}#it.body()#h(.3em)#box(width:1fr,repeat[.])#h(.3em)#folio(dest)
    ]))
  }
  let front(t,c,k,en:false)={
    let f=if en{latin-serif}else{sans}
    show heading:it=>block(width:100%,sticky:true,{
      [#metadata(it.location())<shzu-tocdest>]
      centered(t,15pt,f:f)
    })
    heading(t,numbering:none)
    v(7pt)
    set text(font:if en{latin-serif}else{cn},size:10.5pt,top-edge:10.5pt,bottom-edge:0pt)
    set par(leading:2.1pt,spacing:3pt)
    c
    if k.len()>0{
      v(3pt)
      text(weight:"bold",if en{[Key words: ]}else{[关键词：]})+k.join(if en{"; "}else{"；"})
    }
    next()
  }
  if g("design_only")!=true{
    if has("abstract"){front([摘　要],slots.abstract,meta.keywords_list)}
    if has("abstract-en"){front([Abstract],slots.at("abstract-en"),meta.keywords_en_list,en:true)}
  }
  centered([目　录],16pt);v(7pt)
  outline(title:none,depth:2)
  if has("symbols"){next();centered([符号说明],16pt);v(6pt);slots.symbols}
  next();[#metadata(none)<shzu-body>]
  counter(heading).update(0)
  set figure.caption(separator:h(.65em))
  show figure.caption:set align(center)
  show figure.caption:set text(font:sans,size:10.5pt,weight:"bold")
  show figure.caption:set par(first-line-indent:0pt,leading:3pt,spacing:0pt)
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:table):set figure.caption(position:top)
  show table:set text(font:cn,size:10.5pt)
  show table:set par(first-line-indent:0pt,spacing:0pt,leading:2pt)
  set math.equation(number-align:right,supplement:[式])
  set footnote(numbering:"①")
  show footnote.entry:set text(font:cn,size:9pt)
  show footnote.entry:set par(first-line-indent:0pt,spacing:0pt,leading:2pt)
  let pieces(c)=if c.func()==[].func(){c.children}else{(c,)}
  let reset()={
    counter(figure.where(kind:image)).update(0)
    counter(figure.where(kind:table)).update(0)
    counter(math.equation).update(0)
  }
  let chapters(c,appendix:false)={
    let n=0
    for x in c{
      if x.func()==heading and x.depth==1{
        if appendix{next()}
        n+=1;reset();x
      }else{
        let k=calc.max(1,n)
        set figure(numbering:i=>numbering(if appendix{"A-1"}else{"1-1"},k,i))
        set math.equation(numbering:i=>[(#numbering(if appendix{"A-1"}else{"1-1"},k,i))])
        x
      }
    }
  }
  chapters(pieces(slots.body))
  if g("ai_tool")!="" or g("ai_version")!="" or g("ai_use")!=""{
    next();heading([人工智能工具使用说明],numbering:none)
    if g("ai_tool")!=""{par([工具名称：#g("ai_tool")])}
    if g("ai_version")!=""{par([版本号：#g("ai_version")])}
    if g("ai_use")!=""{par([用途：#g("ai_use")])}
  }
  if slots.bibliography!=none and slots.bibliography!=[]{next();heading([参考文献],numbering:none);render-bib(slots.bibliography)}
  if has("appendix"){
    next();counter(heading).update(0)
    set heading(numbering:ap)
    let xs=pieces(slots.appendix)
    let k=xs.position(x=>x.func()==heading and x.depth==1)
    if k==none{heading([附录],numbering:none);chapters(xs,appendix:true)}
    else{
      let prefix=xs.slice(0,k)
      let anchor=if prefix.len()>0 and repr(prefix.last().func())=="context"{(prefix.pop(),)}else{()}
      chapters(anchor+(xs.at(k),)+prefix+xs.slice(k+1),appendix:true)
    }
  }
  if has("acknowledgements") and not meta.is_blind{next();heading([致谢],numbering:none);slots.acknowledgements}
}
