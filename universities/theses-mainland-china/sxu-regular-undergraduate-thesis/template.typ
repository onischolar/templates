#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  let b=meta.is_blind
  let g(k)=meta.at(k,default:"")
  let names=if b{()}else{meta.authors.map(a=>a.name)}
  let duplex=g("duplex")==true
  let hei=latin-serif.slice(0,-2)+zh-sans
  let br()=pagebreak(weak:true)
  let has(k)=k in slots and slots.at(k)!=[]
  let nodes(c)=if c.func()==[].func(){c.children}else{(c,)}
  let heading-label(..a)={
    let s=a.pos();let n=s.last()
    if s.len()==1{[#numbering("一",n)、#h(.4em)]}
    else if s.len()==2{[（#numbering("一",n)）#h(.4em)]}
    else if s.len()==3{[#n.#h(.5em)]}else{[（#n）#h(.5em)]}
  }
  let cent(c,n:22pt,f:hei,w:"bold")=align(center,{
    set par(first-line-indent:0pt,justify:false,leading:5.7pt,spacing:0pt)
    text([#c],font:f,size:n,weight:w,tracking:0pt)
  })
  let mark(label,v,font:zh-kai)={
    set par(first-line-indent:0pt,justify:true,leading:5.7pt,spacing:5.7pt)
    text(label,font:if font==latin-serif{latin-serif}else{hei},weight:"bold")
    h(1em);text(v,font:font)
  }
  let label(t,before:16.2pt,after:8.1pt,listed:true)={
    show heading:it=>block(sticky:true,above:before,below:after,{
      set par(first-line-indent:0pt,justify:false);text(it.body,font:hei,size:10.5pt)
    })
    heading(t,numbering:none,outlined:listed)
  }
  show:oni-academic-defaults
  set document(title:meta.title,author:names)
  set page(paper:"a4",margin:if duplex{(top:25mm,bottom:25mm,inside:25mm,outside:20mm)}
    else{(top:25mm,bottom:25mm,left:25mm,right:20mm)},header:none,numbering:none,
    footer:context align(if duplex and not calc.odd(here().page()){left}else{right},
      text(counter(page).display("1"),font:latin-serif,size:9pt)),footer-descent:5mm)
  set text(font:zh-serif,size:10.5pt,tracking:.36pt,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),justify:true,leading:5.7pt,spacing:5.7pt)
  v(16.2pt);cent(meta.title)
  if g("subtitle")!=""{v(4pt);cent(g("subtitle"),n:16pt,f:zh-kai,w:"regular")}
  if not b{
    if names.len()>0{v(8.1pt);cent(names.join("、"),n:16pt,f:zh-kai,w:"regular")}
    if g("advisor")!=""{v(3pt);cent([指导教师：#g("advisor")],n:16pt,f:zh-kai,w:"regular")}
  }
  if has("abstract"){
    v(16.2pt);mark([内容提要],slots.abstract)
  }
  if meta.keywords_list.len()>0{mark([关键词],meta.keywords_list.join("；"))}
  let headings=nodes(slots.body).filter(x=>x.func()==heading)
  set heading(numbering:heading-label)
  if g("include_contents")==true or (g("include_contents")=="" and headings.len()>=6){
    label([目录],listed:false)
    show outline.entry:it=>block({
      set par(first-line-indent:0pt,justify:false)
      link(it.element.location(),it.indented(it.prefix(),[
        #it.body()#h(.4em)#box(width:1fr,it.fill)#h(.4em)#context counter(page).at(it.element.location()).first()
      ]))
    })
    outline(title:none,indent:1em)
    br()
  }else{v(20pt)}
  show heading:it=>{
    let k=it.level
    set text(font:if k==1{hei}else if k==2{zh-kai}else{zh-serif},size:10.5pt,weight:if k==1{"bold"}else{"regular"})
    set par(first-line-indent:0pt,justify:false,leading:5.7pt,spacing:0pt)
    block(sticky:true,above:8.1pt,below:8.1pt,it)
  }
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:table):set figure.caption(position:top)
  set figure.caption(separator:h(.6em))
  show figure.caption:set align(center)
  show figure.caption:set text(font:zh-serif,size:10.5pt)
  show figure.caption:set par(first-line-indent:0pt,leading:2pt,spacing:0pt)
  set table(align:center+horizon,stroke:none,inset:(x:4pt,y:4pt))
  show table:set text(size:10.5pt)
  show table:set par(first-line-indent:0pt,leading:2pt,spacing:0pt)
  show figure.where(kind:table):fl=>{
    let tb=nodes(fl.body).find(x=>x.func()==table)
    let styled=tb!=none and not tb.children.any(x=>x.func()==table.hline)
    show figure.caption.where(kind:table):it=>if not styled{it}
    show table:it=>{
      let hd=it.children.at(0,default:none)
      if styled and hd!=none and hd.func()==table.header and not it.children.any(x=>x.func()==table.hline){
        let n=hd.children.len()
        let cap=if fl.caption==none{()}else{(table.cell(colspan:n,inset:(top:5pt,bottom:5pt),context
          [表#numbering(fl.numbering,..counter(figure.where(kind:table)).at(fl.location()))#h(.6em)#fl.caption.body]),)}
        table(columns:(1fr,)*n,table.header(..cap,table.hline(stroke:1.2pt),..hd.children,table.hline(stroke:.65pt)),
          ..it.children.slice(1),table.hline(stroke:1.2pt))
      }else{it}
    }
    block(breakable:true,above:8.1pt,below:8.1pt,fl)
  }
  set math.equation(number-align:right,supplement:[式])
  set footnote.entry(separator:line(length:28mm,stroke:.5pt))
  show footnote.entry:set text(font:zh-kai,size:9pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:4pt)
  slots.body
  if has("endnotes"){label([注释],before:32.4pt);slots.endnotes}
  if slots.bibliography!=none and slots.bibliography!=[]{
    label([参考文献],before:32.4pt)
    render-bib(slots.bibliography,size:10.5pt,leading:5.7pt,entry-spacing:5.7pt)
  }
  if has("abstract-en") or g("title_en")!="" or meta.keywords_en_list.len()>0{
    v(32.4pt)
    if g("title_en")!=""{cent(g("title_en"),n:14pt,f:latin-serif);v(16.2pt)}
    if has("abstract-en"){mark([Abstract],slots.at("abstract-en"),font:latin-serif)}
    if meta.keywords_en_list.len()>0{mark([Keywords],meta.keywords_en_list.join("; "),font:latin-serif)}
  }
  let render-appendix(doc, bare:none, transform:x=>x) = {
    counter(heading).update(0)
    set heading(numbering:(..args)=>{
      let ns=args.pos()
      if ns.len()==1 { "附录 " + numbering("A",ns.first()) + " " }
      else { numbering("A.1",..ns) + " " }
    },supplement:[节])
    let part(run)=if run.len()>0{context{
      let letter=numbering("A",calc.max(1,counter(heading).get().first()))
      let num(n)=letter+str(n)
      show figure.where(kind:image):set figure(numbering:num)
      show figure.where(kind:table):set figure(numbering:num)
      set math.equation(numbering:n=>"("+num(n)+")",supplement:[式])
      transform(run.join())
    }}
    let items=if doc.func()==[].func(){doc.children}else{(doc,)}
    let run=()
    if not items.any(it=>it.func()==heading and it.depth==1){
      if bare==none{heading(numbering:none)[附录]}else{bare}
      counter(heading).update(1)
      counter(figure.where(kind:image)).update(0)
      counter(figure.where(kind:table)).update(0)
      counter(math.equation).update(0)
    }
    for it in items{
      if it.func()==heading and it.depth==1{
        part(run)
        run=()
        counter(figure.where(kind:image)).update(0)
        counter(figure.where(kind:table)).update(0)
        counter(math.equation).update(0)
        it
      }else{run.push(it)}
    }
    part(run)
  }
  if has("appendix"){pagebreak(weak:true);render-appendix(slots.appendix, bare:{br();label([附录])})}
  if not b and has("acknowledgements"){label([致谢],before:24.3pt);slots.acknowledgements}
}
