#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta:(:),slots:(:))={
  show: oni-academic-defaults
  set footnote(numbering: page-footnotes("①"))
  show: oni-figures
  let m(k)=meta.at(k,default:"")
  let s(k)=slots.at(k,default:none)
  let has(v)=v not in (none,"",[],[ ])
  let signed=not meta.is_blind
  let authors=if signed {meta.authors}else{()}
  let all-units=authors.map(a=>a.affiliation_list).flatten()
  let units=all-units.map(u=>u.name).filter(has).dedup()
  let byline(en:false)=authors.filter(a => not en or a.at("name_en", default: "") not in (none, "")).map(a=>{
    let ids=a.affiliation_list.map(u=>u.name).filter(u=>u in units).dedup().map(u=>str(units.position(x=>x==u)+1))
    [#if en and has(a.at("name_en",default:"")) {a.name_en}else{a.name}#if en and units.len()>1 and ids.len()>0 {super(ids.join(","))}]
  }).join(if en {", "}else{[　]})
  let addresses(en:false)=units.enumerate().map(((i,u))=>{
    let a=all-units.find(v=>v.name==u and has(v.at("name_en",default:"")))
    [#if units.len()>1 [#(i+1). ]#if en and a!=none {a.name_en}else{u}]
  }).join(if en {"; "}else{"；"})
  let refs-mode=m("references_mode")
  let endrefs=refs-mode=="bibliography"
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:(x:28mm,y:25mm),numbering:"1",number-align:center+bottom)
  set text(font:zh-serif,lang:"zh",size:10.5pt,top-edge:10.5pt,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:6pt,spacing:6pt,justify:true)
  let row(c,size:10.5pt,font:zh-serif,weight:"regular",pos:left,above:0pt,below:6pt,sticky:false)=block(width:100%,above:above,below:below,sticky:sticky,{
    set text(font:font,size:size,weight:weight,top-edge:size,bottom-edge:0pt)
    set par(first-line-indent:0pt,leading:size*.5,spacing:size*.5,justify:pos==left)
    align(pos,c)
  })
  row(meta.title,font:zh-serif,size:22pt,pos:center,below:10pt,sticky:true)
  if has(m("subtitle")) {row([—#sym.dash.em #m("subtitle")],font:zh-fangsong,size:15pt,pos:center,below:10pt,sticky:true)}
  if authors.len()>0 {row(byline(),font:zh-kai,size:12pt,pos:center,below:10pt,sticky:true)}
  // Source: home-page collection fields, before independent explanation/reference footnotes.
  let notes=()
  if signed {
    for (k,l) in (("received","收稿日期"),("funding","基金项目"),("author_bio","作者简介")) {
      if has(m(k)) {notes.push([*#l：*#m(k)])}
    }
    if units.len()>0 {
      notes.push([*作者单位：*#addresses()])
    }
    let emails=authors.filter(a=>has(a.at("email",default:""))).map(a=>[#a.name：#a.email])
    if emails.len()>0 {notes.push([*电子邮箱：*#emails.join("；")])}
  }
  if notes.len()>0 {
    footnote(numbering:n=>[],{
      set text(font:zh-serif,size:8.5pt)
      set par(first-line-indent:0pt,leading:4pt,spacing:4pt,justify:false)
      for c in notes {block(c)}
    })

  }
  if has(s("abstract")) {row([#text(font:zh-strong,weight:"bold")[摘要：]#s("abstract")],font:zh-kai,size:10pt)}
  if meta.keywords_list.len()>0 {row([#text(font:zh-strong,weight:"bold")[关键词：]#meta.keywords_list.join("；")],font:zh-kai,size:10pt)}
  let ids=(("classification","中图分类号"),("document_code","文献标识码")).filter(((k,l))=>has(m(k)))
  if ids.len()>0 {row(ids.map(((k,l))=>[*#l：*#m(k)]).join([　　]),size:9pt)}
  let has-front-note=notes.len()>0
  
  show footnote.entry:set text(font:zh-serif,size:8.5pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:4pt,spacing:4pt,justify:false)
  let hnum(..args)={
    let n=args.pos()
    if n.len()==1 {numbering("一、",n.last())}
    else if n.len()==2 {numbering("（一）",n.last())}
    else if n.len()==3 {numbering("1.",n.last())}
    else {numbering("（1）",n.last())}
  }
  set heading(numbering:hnum,supplement:[节])
  show heading:set text(font:zh-serif,size:10.5pt)
  show heading.where(level:1):set text(font:zh-kai,size:14pt)
  show heading.where(level:1):set align(center)
  show heading.where(level:1):set par(first-line-indent:0pt,justify:false)
  show heading.where(level:2):set par(first-line-indent:1em,justify:false)
  show heading.where(level:1):set block(above:8pt,below:8pt,sticky:true)
  show heading.where(level:2):set block(above:6pt,below:6pt,sticky:true)
  show heading.where(level:3):it=>[
    #if it.numbering!=none {context numbering(it.numbering,..counter(heading).at(it.location()))}
    #it.body#h(.5em)
  ]
  show heading.where(level:4):it=>[
    #if it.numbering!=none {context numbering(it.numbering,..counter(heading).at(it.location()))}
    #it.body#h(.5em)
  ]
  set figure(numbering:"1",gap:5pt)
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表],gap:6pt)
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.where(kind:table):set figure.caption(position:top)
  set figure.caption(separator:h(.5em))
  show figure.caption:set text(font:zh-strong,size:9pt)
  show figure.caption:set par(first-line-indent:0pt,leading:4pt,justify:false)
  show figure.caption:set align(center)
  show figure:set block(above:6pt,below:6pt)
  set table(align:left+top)
  show table.cell:set text(font:zh-serif,size:9pt)
  show table.cell:set par(first-line-indent:0pt,leading:4pt,spacing:4pt,justify:false)
  set math.equation(numbering:"(1)",supplement:[式])
  if has(s("body")) {oni-run-in-headings(s("body"),levels:(3,4))}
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
        oni-run-in-headings(appendix-content,levels:(3,4))
      }
      counter(heading).update(heading-before)
      counter(figure.where(kind:image)).update(image-before)
      counter(figure.where(kind:table)).update(table-before)
      counter(math.equation).update(equation-before)
    }
  }
  if signed and has(s("acknowledgements")) {row([致谢：#s("acknowledgements")])}
  if endrefs {
    let refs=s("bibliography")
    if has(refs) {
      row([参考文献：],font:zh-strong,weight:"bold",above:8pt,sticky:true)
      render-bib(refs,size:9pt,leading:4pt,entry-spacing:4pt)
    }
  } else {
    let manual=s("bib_manual")
    if has(manual) {
      row([补充注释：],font:zh-strong,weight:"bold",above:8pt,sticky:true)
      render-bib(manual,size:9pt,leading:4pt,entry-spacing:4pt)
    }
  }
  if has(m("title_en")) or has(s("abstract-en")) or meta.keywords_en_list.len()>0 or authors.any(oni-a => oni-a.at("name_en", default: "") not in (none, "")) {
    if has(m("title_en")) {row(m("title_en"),font:latin-serif,size:12pt,weight:"bold",pos:center,above:14pt,sticky:true)}
    if authors.any(oni-a => oni-a.at("name_en", default: "") not in (none, "")) {row(byline(en:true),font:latin-serif,pos:center)}
    if units.len()>0 and (authors.any(oni-a => oni-a.at("name_en", default: "") not in (none, "")) or authors.any(oni-a => oni-a.at("affiliation_list", default: ()).any(oni-u => oni-u.at("name_en", default: "") not in (none, "")))) {row([( #addresses(en:true) )],font:latin-serif,size:9.5pt,pos:center)}
    if has(s("abstract-en")) {row([*Abstract:* #s("abstract-en")],font:latin-serif,size:10pt)}
    if meta.keywords_en_list.len()>0 {row([*Key words:* #meta.keywords_en_list.join("; ")],font:latin-serif,size:10pt)}
  }
}
