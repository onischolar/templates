#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  let g(k)=meta.at(k,default:"")
  let blind=meta.is_blind
  let names=if blind{()}else{meta.authors.map(x=>x.name)}
  let p(k)=if blind{""}else{g(k)}
  let face=latin-serif+zh-serif
  let paper=(paper:"a4",margin:(top:20mm,bottom:20mm,inside:25mm,outside:20mm))
  let cover=(paper:"a4",margin:(top:16.5mm,bottom:20mm,left:31.7mm,right:31.7mm))
  let cen(c,n:16pt,f:face,w:"bold")=align(center,{
    set par(first-line-indent:0pt,leading:4pt,spacing:0pt,justify:false)
    text([#c],font:f,size:n,weight:w)
  })
  let leaf(c)=page(..cover,header:none,footer:none,numbering:none,c)
  let new()=pagebreak(weak:true)
  let odd()={ [#metadata(none)<jn-before-recto>];pagebreak(weak:true,to:"odd");[#metadata(none)<jn-after-recto>] }
  let nodes(c)=if c.func()==[].func(){c.children}else{(c,)}
  let root(x)=x.func()==heading and x.at("depth",default:x.at("level",default:1))==1
  let blank(p)=query(<jn-before-recto>).zip(query(<jn-after-recto>)).any(((a,b))=>a.location().page() < p and p < b.location().page()) or (not ("abstract" in slots or "abstract-en" in slots or "symbols" in slots or nodes(slots.body).any(root)) and query(<jn-before-recto>).at(0,default:none)!=none and query(<jn-before-recto>).first().location().page()==p)
  let chapter(..ps)=if ps.pos().len()==1{[第#ps.pos().first()章]}else{numbering("1.1",..ps.pos())}
  let design=g("design")==true
  show:oni-academic-defaults
  set document(title:meta.title,author:names)
  set text(font:face,size:12pt,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:3pt,spacing:3pt,justify:true)
  leaf({
    set par(first-line-indent:0pt,leading:5pt,justify:false)
    [编号　#p("report_number")]
    v(1fr);align(center,image("wordmark.png",width:86mm));v(20pt)
    cen([本科生毕业论文（设计）],n:32pt);v(1fr)
    align(center,grid(columns:(16mm,111mm),column-gutter:4pt,align:left+horizon,
      text([题目：],size:16pt),block(width:100%,inset:(bottom:4pt),stroke:(bottom:.5pt),cen(meta.title,n:18pt))))
    v(.65fr);cen([#p("college")　学院　#g("major")　专业],n:16pt)
    v(14pt)
    let rows=(("学　号",p("student_id")),("学生姓名",names.join("、")),("指导教师",p("advisor")),
      ..(if p("coadvisor")!=""{(("",p("coadvisor")),)}else{()}))
    align(center,grid(columns:(31mm,80mm),row-gutter:7pt,align:left+horizon,
      ..rows.map(((k,v))=>(text(k,size:16pt),block(width:100%,stroke:(bottom:.4pt),inset:(bottom:3pt),cen(v,n:16pt)))).flatten()))
    v(.8fr);cen(g("date"),n:16pt)
  })
  if not blind and g("declaration_pdf")!=""{oni-embed-pdf-pages(g("declaration_pdf"),pages:(1,))}
  let started(loc)=query(<jn-body>).any(x=>x.location().page()<=loc.page())
  let fmt(loc)=numbering(if started(loc){"1"}else{"I"},..counter(page).at(loc))
  let foot=context if not blank(here().page()){cen(fmt(here()),n:10.5pt,w:"regular")}
  let running=context if not blank(here().page()){
    let marks=query(<jn-running>).filter(x=>x.location().page()<=here().page())
    let mark=marks.at(-1,default:none)
    if mark!=none and (not started(here()) or mark.value==[附录]){
      cen(mark.value,n:9pt,w:"regular")
    }else if started(here()){
      let t=if calc.odd(counter(page).get().first()){meta.title}else{[江南大学学士学位论文]}
      cen(t,n:9pt,w:"regular")
    }
  }
  set heading(numbering:chapter)
  show heading:it=>{
    let l=it.level
    set text(font:face,size:(16pt,14pt,12pt).at(l - 1,default:12pt),weight:"bold")
    set par(first-line-indent:0pt,leading:4pt,spacing:0pt,justify:false)
    align(if l==1{center}else{left},block(sticky:true,below:if l==1{10pt}else{4pt},it))
  }
  let section(t,c,track:true)={new();heading(t,numbering:none,outlined:track);c}
  let kw(t,x,sep)=if x.len()>0{v(6pt);block({set par(first-line-indent:0pt);strong(t);x.join(sep)})}
  let ap-title(letter,c)=[附录#letter：#c]
  let chapters=nodes(slots.body)
  set page(..paper,header:running,header-ascent:3.5mm,footer:foot,footer-descent:4mm,numbering:none)
  counter(page).update(1)
  if "abstract" in slots{section(if design{[设计总说明]}else{[摘　要]},{
    [#metadata(if design{[]}else{[摘要]})<jn-running>];slots.abstract;kw([关键词：],meta.keywords_list,"；")
  },track:false)}
  if "abstract-en" in slots{
    set text(font:latin-serif,lang:"en")
    section([ABSTRACT],{[#metadata([Abstract])<jn-running>];slots.at("abstract-en");kw([Keywords: ],meta.keywords_en_list,"; ")},track:false)
  }
  if chapters.any(root){
    show outline.entry:it=>link(it.element.location(),it.indented(it.prefix(),[
      #it.body() #box(width:1fr,it.fill) #context fmt(it.element.location())
    ]))
    section([目　录],{[#metadata([目录])<jn-running>];set par(first-line-indent:0pt,leading:3pt,spacing:3pt)
      outline(title:none,depth:3,indent:1em)
    },track:false)
  }
  if "symbols" in slots{section([符号说明],{[#metadata([])<jn-running>];slots.symbols},track:false)}
  odd()
  set page(..paper,header:running,header-ascent:3.5mm,footer:foot,footer-descent:4mm,numbering:none)
  counter(page).update(1);[#metadata(none)<jn-body>]
  counter(heading).update(0)
  set figure.caption(separator:h(1em))
  show figure.caption:set align(center)
  show figure.caption:set text(font:face,size:10.5pt)
  show figure.caption:set par(first-line-indent:0pt,leading:3pt)
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:table):f=>{
    show table:it=>{
      let h=it.children.at(0,default:none)
      if h!=none and h.func()==table.header and not it.children.any(k=>k.func()==table.hline){
        let n=h.children.len()
        let repeat=table.cell(colspan:n,inset:0pt,context if here().page()>f.location().page() and f.numbering!=none{
          block(width:100%,inset:(bottom:5pt),cen([续表 #numbering(f.numbering,..counter(figure.where(kind:table)).at(f.location()))],n:10.5pt,f:face))
        })
        table(columns:(1fr,)*n,table.header(repeat,table.hline(stroke:1.5pt),..h.children.map(x=>strong(x)),
          table.hline(stroke:.5pt)),..it.children.slice(1),table.hline(stroke:1.5pt))
      }else{it}
    }
    f
  }
  show quote.where(block:true):set text(font:zh-kai)
  set table(stroke:none,align:center+horizon,inset:(x:4pt,y:6.09pt))
  show table:set text(font:face,size:10.5pt)
  show table:set par(first-line-indent:0pt,leading:3pt,spacing:0pt)
  set math.equation(supplement:[式],number-align:right)
  show math.equation:set par(leading:0pt)
  set footnote.entry(separator:line(length:25%,stroke:.5pt))
  show footnote.entry:set text(font:face,size:9pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:3pt,justify:true)
  set footnote(numbering:i=>context {
    let ns=query(footnote)
    let n=ns.at(i - 1,default:none)
    let j=if n==none{1}else{ns.slice(0,i).filter(x=>x.location().page()==n.location().page()).len()}
    if j<=20{("①②③④⑤⑥⑦⑧⑨⑩⑪⑫⑬⑭⑮⑯⑰⑱⑲⑳".clusters()).at(j - 1)}else{str(j)}
  })
  let reset()={
    counter(figure.where(kind:image)).update(0);counter(figure.where(kind:table)).update(0);counter(math.equation).update(0)
  }
  let series(xs,appendix:false,start:0)={
    let j=start
    let k=xs.position(root)
    let xs=if appendix {
      if k==none{(heading([]),)+xs}
      else if k>0{
        let pre=xs.slice(0,k)
        let anchor=if pre.len()>0 and repr(pre.last().func())=="context"{(pre.pop(),)}else{()}
        anchor+(xs.at(k),)+pre+xs.slice(k+1)
      }else{xs}
    }else{xs}
    for x in xs{
      if root(x){
        (if appendix{new()}else{odd()});reset();j+=1
        if appendix{
          [#metadata([附录])<jn-running>]
          let h=heading(ap-title(numbering("A",j),x.body),numbering:none)
          let tag=x.at("label",default:none)
          if tag==none{h}else{[#h#tag]}
          counter(heading).update((j,0))
        }else{x}
      }else{
        let k=calc.max(1,j)
        let pat=if appendix{"A-1"}else{"1-1"}
        set heading(numbering:if appendix{(..xs)=>numbering("A.1",..xs.pos())}else{chapter})
        set figure(numbering:i=>numbering(pat,k,i))
        set math.equation(numbering:i=>[(#numbering(if appendix{"A-1"}else{"1-1"},k,i))])
        x
      }
    }
  }
  series(chapters)
  if slots.bibliography!=none and slots.bibliography!=[]{
    section([参考文献],{
      let entries=slots.bib_entries;if entries.len()==0{render-bib(slots.bibliography,size:10.5pt,leading:5.3pt,entry-spacing:0pt)}
      else{render-bib(slots.bibliography,size:10.5pt,
        leading:2.6pt,entry-spacing:0pt,hanging-indent:2em)}
    })
  }
  if not blind and "acknowledgements" in slots{section([致　谢],slots.acknowledgements)}
  let pub=not blind and "publications" in slots
  if pub{section([附录A：作者在校期间发表的论文],{[#metadata([附录])<jn-running>];slots.publications})}
  if "appendix" in slots{series(nodes(slots.appendix),appendix:true,start:if pub{1}else{0})}
}
