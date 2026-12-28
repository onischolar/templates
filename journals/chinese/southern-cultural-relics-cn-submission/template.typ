#import "/__oni__/prelude.typ": *

#let oni-template(meta:(:),slots:(:))={
  show: oni-academic-defaults
  show: oni-figures
  let field(k)=meta.at(k,default:"")
  let slot(k)=slots.at(k,default:[])
  let present(x)=x not in (none,"",[],[ ])
  let named=not meta.is_blind
  let authors=if named {meta.authors}else{()}
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:(x:25mm,y:25mm),numbering:"1",number-align:bottom+center)
  set text(font:zh-serif,size:12pt,lang:"zh",top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:7pt,spacing:7pt,justify:true)
  // The journal prints consecutively numbered circled notes at the end.
  let note-label(n)=label("nfww-note-"+str(n))
  let marker(n)=if n <= 50 {numbering("①",n)}else{
    box(baseline:18%,circle(radius:0.63em,stroke:0.45pt,fill:none,inset:0pt,align(center+horizon,text(size:0.76em,str(n)))))
  }
  let bibliography-targets=slots.bib_entries.filter(e=>e.target!=none).map(e=>label(e.target))
  show link:it=>if it.dest in bibliography-targets {it.body}else{it}
  set footnote(numbering:marker)
  set footnote.entry(separator:[],clearance:0pt,gap:0pt)
  show footnote.entry:_=>[]
  show footnote:f=>context {
    let n=counter(footnote).at(f.location()).first()
    super(link(note-label(n),marker(n)))
  }
  let line-item(c,size:11pt,font:zh-serif,weight:"regular",where:left,above:0pt,below:0pt)=block(width:100%,above:above,below:below,{
    set text(font:font,size:size,weight:weight)
    set par(first-line-indent:0pt,leading:5pt,spacing:5pt,justify:where==left)
    align(where,c)
  })
  line-item([#meta.title#if named and present(field("funding")) {super("*")}],size:18pt,font:zh-strong,weight:"bold",where:center,below:12pt)
  if authors.len()>0 {
    for a in authors {
      let units=a.affiliation_list.map(u=>u.name).filter(present).dedup().join("；")
      line-item([#a.name#if present(units) {h(1em); [（#units）]}],size:12pt,where:left)
    }
    v(6pt)
  }
  if named and present(field("funding")) {
    let fund=block(width:100%,{
      line(length:32%,stroke:0.5pt)
      line-item([\* #field("funding")],size:9pt)
    })
    context {
      if measure(fund,width:160mm).height < 160pt {place(bottom,float:true,clearance:6pt,fund)}else{fund}
    }
  }
  if present(slot("abstract")) {line-item([#strong[摘　要：]#slot("abstract")])}
  if meta.keywords_list.len()>0 {line-item([#strong[关键词：]#meta.keywords_list.join("；")])}
  if present(field("classification")) or present(field("document_code")) {
    line-item([
      #if present(field("classification")) { [中图分类号：#field("classification")] }
      #if present(field("document_code")) { h(1em); [文献标志码：#field("document_code")] }
    ])
  }
  {
    set text(lang:"en",font:latin-serif)
    if present(slot("abstract-en")) {line-item([#strong[Abstract:] #slot("abstract-en")],font:latin-serif)}
    if meta.keywords_en_list.len()>0 {line-item([#strong[Keywords:] #meta.keywords_en_list.join("; ")],font:latin-serif,below:8pt)}
  }
  set heading(numbering:(..ns)=>{
    let n=ns.pos()
    if n.len()==1 {numbering("一、",n.last())}
    else if n.len()==2 {
      if field("article_type")=="excavation" {numbering("（一）",n.last())}
      else {numbering("1.",n.last())}
    }
    else if n.len()==3 {
      if field("article_type")=="excavation" {numbering("1.",n.last())}
      else {numbering("（1）",n.last())}
    }
    else {
      if field("article_type")=="excavation" {numbering("（1）",n.last())}
      else {numbering("a)",n.last())}
    }
  },supplement:[节])
  show heading:set block(sticky:true,above:8pt,below:7pt)
  show heading:set par(first-line-indent:0pt,justify:false)
  show heading:set text(font:zh-strong,size:12pt,weight:"bold")
  show heading.where(level:1):set align(center)
  show heading.where(level:1):set text(size:13pt)
  show heading.where(level:2):set align(left)
  set math.equation(numbering:"(1)",supplement:[式])
  show figure.where(kind:image):set figure(supplement:[图],numbering:"一")
  show figure.where(kind:table):set figure(supplement:[表],numbering:"一")
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.where(kind:table):set figure.caption(position:top)
  set figure.caption(separator:h(0.6em))
  show figure.caption:set text(font:zh-serif,size:10.5pt)
  show figure.caption:set par(first-line-indent:0pt,leading:4pt)
  show figure.caption:set align(center)
  show figure:set block(above:6pt,below:6pt)
  set table(align:left+top)
  show table.cell:set align(left+top)
  show table:set text(size:10.5pt)
  show table:set par(first-line-indent:0pt,leading:4pt,justify:false)
  slot("body")
  if named and present(slot("acknowledgements")) {line-item([#strong[附记：]#slot("acknowledgements")],above:6pt)}
  if present(slot("appendix")) {
    let appendix-content = slot("appendix")
    context {
      let heading-before = counter(heading).get()
      let image-before = counter(figure.where(kind:image)).get()
      let table-before = counter(figure.where(kind:table)).get()
      let equation-before = counter(math.equation).get()
      counter(heading).update(0)
      counter(figure.where(kind:image)).update(0)
      counter(figure.where(kind:table)).update(0)
      counter(math.equation).update(0)
      {
        let appendix-number(..nums) = {
          let ns = nums.pos()
          if ns.len() == 1 { "附录 "+numbering("A",ns.first()) }
          else { numbering("A.1",..ns) }
        }
        let appendix-item-number(n) = numbering("A",calc.max(1,counter(heading).get().first()))+str(n)
        set heading(numbering:appendix-number,supplement:[附录])
        set figure(numbering:appendix-item-number)
        show figure.where(kind:image):set figure(numbering:appendix-item-number)
        show figure.where(kind:table):set figure(numbering:appendix-item-number)
        set math.equation(numbering:n=>"("+appendix-item-number(n)+")")
        show math.equation.where(block:true):set math.equation(numbering:n=>"("+appendix-item-number(n)+")")
        show heading.where(level:1): h=>{
          counter(figure.where(kind:image)).update(0)
          counter(figure.where(kind:table)).update(0)
          counter(math.equation).update(0)
          h
        }
        let appendix-children=appendix-content.fields().at("children",default:(appendix-content,))
        if not appendix-children.any(x=>x.func()==heading and x.fields().at("depth",default:0)==1) {
          heading(numbering:none)[附录 A]
        }
        appendix-content
      }
      counter(heading).update(heading-before)
      counter(figure.where(kind:image)).update(image-before)
      counter(figure.where(kind:table)).update(table-before)
      counter(math.equation).update(equation-before)
    }
  }
  context {
    let notes=query(footnote)
    let manual=slots.at("bib_manual",default:none)
    if notes.len()>0 or manual!=none {
      line-item([注释：],size:10.5pt,weight:"bold",above:8pt)
      for f in notes {
        let n=counter(footnote).at(f.location()).first()
        block(width:100%,{
          set text(size:10.5pt)
          set par(first-line-indent:0pt,hanging-indent:1.7em,leading:5pt,spacing:5pt)
          [#marker(n)#note-label(n) #f.body]
        })
      }
      if manual!=none {
        set text(size:10.5pt)
        set par(first-line-indent:0pt,hanging-indent:1.7em,leading:5pt,spacing:5pt)
        manual
      }
    }
  }
  if named and present(field("author_bio")) {line-item([作者简介：#field("author_bio")],size:10.5pt,above:6pt)}
  if named and present(field("correspondence")) {line-item([联系方式：#field("correspondence")],size:10.5pt)}
}
