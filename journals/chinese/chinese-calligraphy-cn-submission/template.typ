#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let g(key)=meta.at(key,default:"")
  let s(key)=slots.at(key,default:[])
  let has(value)=value not in (none,"",[],[ ])
  let named=not meta.is_blind
  let authors=if named {meta.authors}else{()}
  let preview=g("plate_preview")==true
  let note-target(n)=label("calligraphy-note-"+str(n))
  let number-note(n)=numbering("①",n)
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:(left:25mm,right:25mm,top:25mm,bottom:25mm),numbering:"1",number-align:bottom+center)
  set text(font:zh-serif,size:12pt,lang:"zh",top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:7pt,spacing:7pt,justify:true)
  // All notes belong at the end, preserving the document's real note order.
  set footnote(numbering:number-note)
  set footnote.entry(separator:[],clearance:0pt,gap:0pt)
  show footnote.entry:_=>[]
  show footnote:f=>context{
    let n=counter(footnote).at(f.location()).first()
    super(link(note-target(n),number-note(n)))
  }
  block(width:100%,below:12pt,sticky:true,{
    set text(font:zh-serif,size:18pt,weight:"bold")
    set par(first-line-indent:0pt,leading:8pt,justify:false)
    align(center,meta.title)
  })
  if has(s("abstract")) {block(above:5pt,below:5pt,[#strong[摘 要：]#s("abstract")])}
  if meta.keywords_list.len()>0 {block(below:9pt,[#strong[关键词：]#meta.keywords_list.join("　")])}
  set heading(numbering:(..nums)=>{
    let n=nums.pos()
    if n.len()==1 {numbering("一、",n.first())}
    else if n.len()==2 {numbering("（一）",n.last())}
    else if n.len()==3 {numbering("1.",n.last())}
    else {numbering("(1)",n.last())}
  },supplement:[节])
  show heading:set text(font:zh-strong,size:12pt,weight:"bold")
  show heading:set par(first-line-indent:0pt,justify:false)
  show heading:set block(sticky:true,above:8pt,below:7pt)
  set math.equation(numbering:"(1)",supplement:[式])
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.where(kind:table):set figure.caption(position:top)
  set figure.caption(separator:h(0.45em))
  show figure.caption:set text(size:10.5pt)
  show figure.caption:set par(first-line-indent:0pt,leading:5pt)
  show figure.caption:it=>block(width:100%,sticky:it.position==top,align(center,it))
  show figure:set block(above:7pt,below:7pt)
  // The submitted manuscript identifies each plate at its intended position.
  // Only an explicitly requested proof displays the separately supplied images.
  show figure.where(kind:image):it=>if preview {it}else{
    block(width:100%,above:6pt,below:6pt,align(center,[
      图版位置：#it.caption
    ]))
  }
  set table(align:left+top)
  show table.cell:set align(left+top)
  show table:set text(size:10.5pt)
  show table:set par(first-line-indent:0pt,leading:5pt,justify:false)
  slots.body
  if has(s("appendix")) {
    let appendix-content = s("appendix")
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
    if notes.len()>0 or has(s("notes")) or has(s("bibliography")) or has(s("bib_manual")) {
      heading(numbering:none)[注释]
      for f in notes {
        let n=counter(footnote).at(f.location()).first()
        block(width:100%,{
          set text(size:10.5pt)
          set par(first-line-indent:0pt,hanging-indent:2em,leading:5pt,spacing:5pt)
          [#number-note(n)#note-target(n) #f.body]
        })
      }
      if has(s("notes")) {s("notes")}
      if has(s("bibliography")) or has(s("bib_manual")) {
        render-bib(s("bibliography"),size:10.5pt,leading:5pt,hanging-indent:16pt)
      }
    }
  }
  if named {
    if has(s("acknowledgements")) {heading(numbering:none)[致谢];s("acknowledgements")}
    if authors.len()>0 or has(g("author_bio")) or has(g("correspondence")) or has(g("funding")) {
      heading(numbering:none)[作者信息]
      for a in authors {
        [#a.name#if a.affiliation_list.len()>0 [，#a.affiliation_list.map(x=>x.name).filter(has).dedup().join("；")]]
        parbreak()
      }
      if has(g("author_bio")) {[作者简介：#g("author_bio")];parbreak()}
      if has(g("correspondence")) {[通讯地址及联系方式：#g("correspondence")];parbreak()}
      if has(g("funding")) {[项目来源：#g("funding")]}
    }
  }
}
