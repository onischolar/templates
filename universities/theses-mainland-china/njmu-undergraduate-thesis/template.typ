#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  let margin=(top:38mm,bottom:38mm,x:32mm)
  let sheet=(paper:"a4",margin:margin)
  let face=latin-serif+zh-serif
  let anonymous=meta.is_blind
  let g(k)=meta.at(k,default:"")
  let p(k)=if anonymous{""}else{g(k)}
  let names=if anonymous{()}else{meta.authors.map(x=>x.name)}
  let nodes(c)=if c.func()==[].func(){c.children}else{(c,)}
  let root(x)=x.func()==heading and x.at("depth",default:1)==1
  let chapter(..xs)=numbering("1.1.1.1",..xs.pos())
  let cen(c,n:12pt,f:face,w:"regular")=align(center,{
    set par(first-line-indent:0pt,spacing:6pt,leading:6pt,justify:false)
    text([#c],size:n,font:f,weight:w)
  })
  let leaf(c,m:margin)=page(paper:"a4",margin:m,header:none,footer:none,numbering:none,c)
  let new()=pagebreak(weak:true)
  let title(t,c,listed:true)={new();heading(t,numbering:none,outlined:listed);c}
  show:oni-academic-defaults
  set document(title:meta.title,author:names)
  set text(size:12pt,font:face,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:9pt,spacing:9pt,justify:true)
  let ug=true
  let eng=false
  let duplex=meta.at("duplex",default:true)
  let full-title=meta.title
  let logo=align(center,image("school.png",width:124mm))
  let form(rows)={
    set par(first-line-indent:0pt,leading:5pt,spacing:5pt,justify:false)
    grid(columns:(40mm,1fr),row-gutter:13pt,align:left+horizon,
      ..rows.map(((k,b))=>(text(k,font:zh-fangsong,size:16pt),block(width:100%,inset:(bottom:3pt),stroke:(bottom:.45pt),text([#b],font:zh-fangsong,size:16pt)))).flatten())
  }
  let contents-cover(inner:false)={
    let margin=(top:26mm,bottom:22mm,x:26mm)
    page(paper:"a4",margin:margin,header:none,footer:none,numbering:none,{
      v(10mm)
      logo;v(18pt)
      cen("本科生毕业论文（设计）",n:36pt,f:zh-sans,w:"bold")
      v(1fr)
      let title-row=grid(columns:(40mm,1fr),[题　目：],block(width:100%,inset:(bottom:4pt),stroke:(bottom:.55pt),text(full-title,size:18pt,font:if eng{latin-serif}else{zh-fangsong},weight:"bold")))
      set par(first-line-indent:0pt,leading:5pt,spacing:5pt,justify:false)
      title-row;v(26pt)
      form(if ug{
        (("姓　名：",names.join("、")),("学　号：",p("student_id")),("学　院：",p("department")),
          ("专　业：",g("major")),("指导教师：",p("advisor")),("职　称：",p("advisor_rank")),("答辩时间：",p("date")))
      }else{
        (("研究生：",names.join("、")),("指导教师：",p("advisor")),("学科专业：",g("major")),("学院名称：",p("department")),("论文答辩时间：",g("date")))
      })
      v(.35fr)
    })
  }
  contents-cover()
  if not anonymous{
    if g("proof_pdf")!=""{oni-embed-pdf-pages(g("proof_pdf"),pages:(1,))}
    else{page(paper:"a4",margin:0pt,header:none,footer:none,numbering:none,image("integrity.png",width:210mm,height:297mm,fit:"contain"))}
  }
  let paged(loc)={
    let m=query(<njmu-main>).at(0,default:none)
    m!=none and loc.page()>=m.location().page()
  }
  let body=nodes(slots.body)
  set heading(numbering:chapter)
  show heading: it=>{
    let n=it.level
    set text(font:if eng{zh-strong}else{zh-sans+latin-serif},weight:"bold",size:16pt)
    set par(first-line-indent:0pt,leading:6pt,spacing:6pt,justify:false)
    align(if n==1 and it.numbering==none{center}else{left},block(above:if n==1{10pt}else{8pt},below:9pt,sticky:true,it))
  }
  set page(..sheet,header-ascent:10mm,footer-descent:10mm,
    header:none,
    footer:context if paged(here()){cen(counter(page).display("1"),n:10.5pt)},numbering:none)
  if body.any(root){
    show outline.entry:it=>link(it.element.location(),it.indented(it.prefix(),[
      #text(it.body(),size:12pt)#h(.25em)#box(width:1fr,it.fill)#h(.25em)
      #context counter(page).at(it.element.location()).first()
    ]))
    title(if eng{[Table of Contents]}else{[目　录]},outline(title:none,depth:3,indent:1em),listed:false)
  }
  if duplex and ("abstract" in slots or "abstract-en" in slots){pagebreak(weak:true,to:"odd")}else{new()};counter(page).update(1);[#metadata(none)<njmu-main>]
  let kw(t,k,sep)=if k.len()>0{v(20pt);block({set par(first-line-indent:0pt);strong(t);k.join(sep)})}
  if "abstract" in slots and (not eng or "abstract-en" in slots){
    heading(if eng{[Chinese Abstract]}else{[中文摘要]},numbering:none)
    if eng and g("title_cn")!=""{cen(g("title_cn"),n:16pt,f:zh-sans,w:"bold");v(12pt)}
    slots.abstract;kw([关键词：],meta.keywords_list,"；")
  }
  if "abstract-en" in slots or (eng and "abstract" in slots){
    set text(font:latin-serif,lang:"en")
    new();cen(if eng{full-title}else{g("title_en")},n:16pt,f:latin-serif,w:"bold")
    heading(if eng{[English Abstract]}else{[英文摘要]},numbering:none)
    if "abstract-en" in slots{slots.at("abstract-en");kw([Keywords: ],meta.keywords_en_list,"; ")}
    else{slots.abstract;kw([Keywords: ],meta.keywords_list,"; ")}
  }
  if "foreword" in slots{title(if eng{[Foreword]}else{[前言]},slots.foreword)}
  new();counter(heading).update(0)
  set figure.caption(separator:h(1em))
  show figure.caption:set align(center)
  show figure.caption:set text(font:if ug{zh-strong}else{face},weight:if ug{"bold"}else{"regular"},size:10.5pt)
  show figure.caption:set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:table): f=>{
    show figure.caption:set text(font:zh-strong)
    show table:it=>{
      let h=it.children.at(0,default:none)
      if h!=none and h.func()==table.header and not it.children.any(k=>k.func()==table.hline){
        let n=it.columns.len()
        let repeat=table.cell(colspan:n,inset:0pt,context if here().page()>f.location().page() and f.numbering!=none{
          cen([#(if eng{[Table]}else{[表]}) #numbering(f.numbering,..counter(figure.where(kind:table)).at(f.location()))（续）],n:10.5pt);v(4pt)
        })
        table(columns:it.columns,align:it.align,table.header(repeat,table.hline(stroke:1.2pt),..h.children,table.hline(stroke:.5pt)),
          ..it.children.slice(1),table.hline(stroke:1.2pt))
      }else{it}
    }
    f
  }
  set table(stroke:none,align:center+horizon,inset:(x:4pt,y:4pt))
  show table:set text(font:face,size:10.5pt)
  show table:set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
  set math.equation(supplement:if eng{[Equation]}else{[式]},number-align:right)
  show footnote.entry:set text(font:face,size:9pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
  set footnote(numbering:i=>context{
 let ns=query(footnote)
 let this=ns.at(i - 1,default:none)
 let j=if this==none{1}else{ns.slice(0,i).filter(x=>x.location().page()==this.location().page()).len()}
 str(j)
  })
  let reset()={
    counter(figure.where(kind:image)).update(0);counter(figure.where(kind:table)).update(0);counter(math.equation).update(0)
  }
  let series(items,appendix:false)={
    let n=0
    for x in items{
      if root(x){
        if appendix{new();reset()};n+=1
        if appendix{
          [#metadata(n)<njmu-app>]
          let h=heading([#(if eng{"Appendix"}else{"附录"}) #numbering("A",n)　#x.body],numbering:none)
          let tag=x.at("label",default:none)
          if tag==none{h}else{[#h#tag]}
          counter(heading).update((n,0))
        }else{x}
      }else{
        let i=calc.max(1,n)
        let f=if appendix{"A.1"}else{"1"}
        set heading(numbering:if appendix{(..xs)=>numbering("A.1",..xs.pos())}else{chapter})
        set figure(numbering:k=>numbering(f,..(if appendix{(i,k)}else{(k,)})))
        set math.equation(numbering:k=>[（#numbering(f,..(if appendix{(i,k)}else{(k,)}))）])
        x
      }
    }
  }
  series(body)
  if slots.bibliography!=none and slots.bibliography!=[]{
 title(if eng{[References]}else{[参考文献]},render-bib(slots.bibliography,size:12pt,leading:9pt,entry-spacing:9pt))
  }
  if "literature-review" in slots{
 title(if eng{[Literature Review]}else{[文献综述]},slots.at("literature-review"))
 if "literature-review-bibliography" in slots{
   heading(if eng{[References]}else{[参考文献]},numbering:none,outlined:false);slots.at("literature-review-bibliography")
 }
  }
  if "appendix" in slots{
 let original=nodes(slots.appendix)
 let first=original.position(root)
 let xs=if first==none{(heading(depth:1,[]),)+original}else{
   let prefix=original.slice(0,first)
   let anchor=prefix.last(default:none)
   let anchored=anchor!=none and anchor.func()==(context {}).func()
   (if anchored{(anchor,)}else{()})+(original.at(first),)+(if anchored{prefix.slice(0,-1)}else{prefix})+original.slice(first+1)
 }
 series(xs,appendix:true)
  }
  if not anonymous and "acknowledgements" in slots{title(if eng{[Acknowledgements]}else{[致谢]},slots.acknowledgements)}
}
