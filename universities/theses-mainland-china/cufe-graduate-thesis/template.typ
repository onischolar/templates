
#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib, oni-bib-default
#let oni-template(meta:(:),slots:(:))={
  let margin=(top:28mm,bottom:28mm,left:25mm,right:25mm)
  let sheet=(paper:"a4",margin:margin)
  let face=latin-serif+zh-serif
  let g(k)=meta.at(k,default:"")
  let anonymous=meta.is_blind
  let p(k)=if anonymous{""}else{g(k)}
  let ns=if anonymous{()}else{meta.authors.map(a=>a.name)}
  let author=ns.join("、")
  let chapter(..xs)={
    let a=xs.pos()
    if a.len()==1{[第#a.first()章]}
    else if a.len()<=3{numbering("1.1.1",..a)}
    else{numbering(("1.","(1)","①").at(a.len() - 4,default:"a."),a.last())}
  }
  let root(x)=x.func()==heading and x.depth==1
  let nodes(c)=if c.func()==[].func(){c.children}else{(c,)}
  let cen(body,n:12pt,font:face,w:"regular")=align(center,{
    set par(first-line-indent:0pt,spacing:0pt,leading:6pt,justify:false)
    text([#body],size:n,font:font,weight:w)
  })
  let leaf(c)=page(..sheet,header:none,footer:none,numbering:none,c)
  let folio=context cen(counter(page).display("1"),n:10.5pt)
  show: oni-academic-defaults
  set document(title:meta.title,author:ns)
  set text(font:face,size:12pt,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:8pt,spacing:8pt,justify:true)
  let degree=if g("doctoral")==true{"博士"}else{"硕士"}
  let cover-name=if anonymous{g("anon_no")}else{author}
  let cover-en=if anonymous{g("anon_no")}else{g("student_en")}
  leaf({
    v(1fr);cen(meta.title,n:16pt);v(12pt);cen(g("title_en"),n:16pt,font:latin-serif)
    v(1fr);cen(cover-name,n:16pt);v(8pt);cen(cover-en,n:16pt,font:latin-serif);v(1fr)
  })
  leaf({
    v(.65fr);cen([中央财经大学],n:24pt,w:"bold")
    v(14pt);cen(degree+"学位论文",n:22pt,font:zh-sans,w:"bold")
    v(1fr);cen(meta.title,n:16pt,font:zh-sans,w:"bold")
    v(1fr)
    let fields=(("论文题目：",meta.title),("作者姓名：",cover-name),("学　　号：",p("student_id")),
      ("院　　系：",p("department")),("专　　业：",g("major")),("研究方向：",g("research")),
      ("指导教师：",p("advisor")),("导师职称：",p("advisor_title")),("日　　期：",g("date")))
    align(center,block(width:87%,grid(columns:(auto,1fr),column-gutter:6pt,row-gutter:10pt,
      ..fields.filter(x=>x.last()!="").map(((k,v))=>(text(k,size:14pt),text([#v],size:14pt))).flatten())))
    v(1fr)
  })
  if not anonymous{
    for (k,s) in (("authorization_pdf","authorization"),("statement_pdf","declaration")){
      if g(k)!=""{oni-embed-pdf-pages(g(k),pages:(1,))}
      else if s in slots{leaf(slots.at(s))}
    }
  }
  set heading(numbering:chapter)
  show heading: it=>{
    let l=it.level
    set text(font:zh-sans,weight:"bold",size:(15pt,14pt,12pt).at(l - 1,default:12pt))
    set par(first-line-indent:0pt,leading:5pt,spacing:0pt,justify:false)
    align(if l<=2{center}else{left},block(above:if l==1{18.4pt}else{11.5pt},below:11.5pt,sticky:true,it))
  }
  let new()=pagebreak(weak:true)
  let title(t,c,listed:true)={new();heading(t,numbering:none,outlined:listed);c}
  let kw(tag,x,sep)=if x.len()>0{
    block({set par(first-line-indent:2em);strong(tag);x.join(sep)})
  }
  let body=nodes(slots.body)
  set page(..sheet,header:none,footer:none,numbering:none)
  if "abstract" in slots{
    cen([中文摘要],n:16pt);v(12pt);slots.abstract;kw([关键词：],meta.keywords_list,"；");new()
  }
  if "abstract-en" in slots{
    cen([Abstract],n:16pt,font:latin-serif);v(12pt)
    slots.at("abstract-en");kw([Keywords: ],meta.keywords_en_list,"; ");new()
  }
  if body.any(root){
    cen([目　录],n:16pt);v(12pt)
    show outline.entry:it=>link(it.element.location(),it.indented(it.prefix(),[
      #text(it.body(),size:12pt)#h(.3em)#box(width:1fr,it.fill)#h(.3em)#context counter(page).at(it.element.location()).first()
    ]))
    outline(title:none,depth:2,indent:2em);new()
  }
  set page(..sheet,header:if g("running_head")==true{cen(meta.title,n:10.5pt)}else{none},
    header-ascent:10mm,footer:folio,footer-descent:6mm,numbering:none)
  counter(page).update(1)
  if "preface" in slots{heading([前言],numbering:none);slots.preface}
  counter(heading).update(0)
  set figure.caption(separator:h(1em))
  show figure.caption:set align(center)
  show figure.caption:set text(font:face,size:10.5pt)
  show figure.caption:set par(first-line-indent:0pt,leading:4pt)
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:table): f=>{
    show table:it=>{
      let h=it.children.at(0,default:none)
      if h!=none and h.func()==table.header and not it.children.any(k=>k.func()==table.hline){
        table(columns:(1fr,)*h.children.len(),
          table.header(table.hline(stroke:1.2pt),..h.children,table.hline(stroke:.5pt)),
          ..it.children.slice(1),table.hline(stroke:1.2pt))
      }else{it}
    }
    f
  }
  set table(stroke:none,align:center+horizon,inset:(x:4pt,y:4pt))
  show table:set text(font:face,size:10.5pt)
  show table:set par(first-line-indent:0pt,leading:4pt,spacing:0pt)
  set math.equation(supplement:[式],number-align:right,numbering:n=>[（#n）])
  show math.equation:set par(leading:0pt)
  show footnote.entry:set text(font:face,size:10.5pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:4pt)
  set footnote.entry(separator:line(length:52.5mm,stroke:1pt))
  set footnote(numbering:"1")
  for x in body{
    if root(x){new()}
    x
  }
  if slots.bibliography!=none and slots.bibliography!=[]{
    let labeled=if slots.bib_entries.any(e=>e.label!=none){slots.bib_entries}else{slots.bib_entries.sorted(key: e => e.at("order", default: e.index)).enumerate().map(((i,r))=>(..r,label:[\[#(i + 1)\]]))}
    title([参考文献],render-bib({slots.at("bib_manual", default: none);oni-bib-default(mode:"hanging",entries:labeled)},size:12pt,leading:10pt,entry-spacing:0pt))
  }
  if "appendix" in slots{
    new();let n=0
    counter(heading).update(0)
    counter(figure.where(kind:image)).update(0)
    counter(figure.where(kind:table)).update(0)
    counter(math.equation).update(0)
    set heading(numbering:"A.1")
    set figure(numbering:k=>numbering("A1",calc.max(1,counter(heading).get().first()),k))
    set math.equation(numbering:k=>[(#numbering("A1",calc.max(1,counter(heading).get().first()),k))])
    let xs=nodes(slots.appendix)
    let first=xs.position(root)
    if first==none{heading([附录 A],numbering:none);counter(heading).update(1)}
    else if first>0{let pre=xs.slice(0,first);let anchor=if pre.len()>0 and repr(pre.last().func())=="context"{(pre.pop(),)}else{()};xs=anchor+(xs.at(first),)+pre+xs.slice(first+1)}
    for x in xs{
      if root(x){
        if n>0{new()}
        n+=1
        counter(heading).update(n - 1)
        counter(figure.where(kind:image)).update(0)
        counter(figure.where(kind:table)).update(0)
        counter(math.equation).update(0)
        let h=heading(x.body,numbering:k=>[附录 #numbering("A",k)：],supplement:[节])
        let tag=x.at("label",default:none)
        if tag==none{h}else{[#h#tag]}
        counter(heading).update((n,0))
      }else{x}
    }
  }
  if not anonymous{
    if "publications" in slots{title([在读期间科研成果],slots.publications)}
    if "afterword" in slots{title([后记],slots.afterword)}
    if "acknowledgements" in slots{title([致谢],slots.acknowledgements)}
  }
}
