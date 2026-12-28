#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let field(k,d:"")=meta.at(k,default:d)
  let content(k)=slots.at(k,default:none)
  let filled(x)=x not in (none,"",[],[ ])
  let named=not meta.is_blind
  let authors=if named {meta.authors} else {()}
  let affiliation-data=authors.map(a=>a.at("affiliation_list",default:())).flatten()
  let affiliations=affiliation-data.map(u=>u.name).filter(filled).dedup()
  let corr=field("corresponding_author").split("；")
  let review=field("article_kind",d:"research")=="review"
  let author(a,english:false)={
    let n=if english {a.at("name_en",default:"")} else {
      if a.name.match(regex("^[一-龥]{2}$"))!=none {a.name.clusters().join("　")} else {a.name}
    }
    let indexes=a.at("affiliation_list",default:()).map(u=>u.name).filter(x=>x in affiliations).dedup().map(x=>str(affiliations.position(y=>y==x)+1))
    let markers=indexes.join(",")
    if a.name in corr {markers+="*"}
    [#n#if markers!="" {super(markers)}]
  }
  let row(c,font:zh-serif,size:10pt,weight:"regular",where:left,pitch:15.6pt,below:4pt,sticky:false)=block(width:100%,above:0pt,below:below,sticky:sticky,{
    set text(font:font,size:size,weight:weight,top-edge:1em,bottom-edge:0pt)
    set par(first-line-indent:0pt,leading:pitch - size,spacing:pitch - size,justify:where==left)
    align(where,c)
  })
  set document(title:meta.title,author:authors.map(a=>a.name))
  // Both official Word forms have the same custom 210 x 280 mm page.
  set page(width:210mm,height:280mm,margin:(left:20mm,right:15mm,top:20mm,bottom:10mm),header:context {
    let folio=counter(page).get().first()
    set text(font:zh-serif,size:8pt)
    set par(first-line-indent:0pt,leading:2pt,spacing:2pt,justify:false)
    if folio==1 {
      align(center,[过 程 工 程 学 报 \ #text(font:latin-serif)[The Chinese Journal of Process Engineering]])
      line(length:100%,stroke:.5pt)
      v(1pt)
      line(length:100%,stroke:.7pt)
    } else {
      grid(columns:(1fr,auto,1fr),align:(left,center,right),if calc.even(folio){str(folio)}else{[]},[过 程 工 程 学 报],if calc.odd(folio){str(folio)}else{[]})
      line(length:100%,stroke:.5pt)
    }
  })
  set text(font:zh-serif,size:10pt,lang:"zh",top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:5.6pt,spacing:5.6pt,justify:true)
  let notes=()
  if named {
    let dates=()
    for (k,label) in (("received_date","收稿"),("revised_date","修回"),("online_date","网络发表")) {
      if filled(field(k)) {dates.push([#label：#field(k)])}
    }
    if dates.len()>0 {notes.push(dates.join("；"))}
    if filled(field("funding")) {notes.push([基金项目：#field("funding")])}
    if filled(field("author_bio")) {notes.push([作者简介：#field("author_bio")])}
    if filled(field("corresponding_info")) {notes.push([通信作者：#field("corresponding_info")])}
    if filled(field("citation_info")) {notes.push([引用格式：#field("citation_info")])}
  }
  show footnote.entry:set text(font:zh-serif,size:8pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:4pt,spacing:4pt,justify:false)
  let english-authors=authors.filter(a=>filled(a.at("name_en",default:"")))
  let en-available=filled(field("title_en")) or filled(content("abstract-en")) or english-authors.len()>0 or meta.keywords_en_list.len()>0 or filled(content("graphical-abstract")) or filled(content("highlights-en"))
  if en-available {
    if filled(field("title_en")) {row(field("title_en"),font:latin-serif,size:16pt,weight:"bold",where:center,pitch:24pt,below:10pt,sticky:true)}
    if notes.len()>0 {footnote(numbering:_=>[],notes.join(linebreak()))}
    if english-authors.len()>0 {
      row(english-authors.map(a=>author(a,english:true)).join(", "),font:latin-serif,size:11pt,where:center,pitch:17pt,below:5pt)
    }
    for (i,u) in affiliations.enumerate() {
      let entry=affiliation-data.find(x=>x.name==u and filled(x.at("name_en",default:"")))
      if entry!=none {row([#(i+1). #entry.name_en],font:latin-serif,size:9pt,where:center,pitch:13pt,below:2pt)}
    }
    let english-summary={
      if filled(content("abstract-en")) {row([#strong[Abstract: ]#content("abstract-en")],font:latin-serif,size:10.5pt,pitch:15.6pt)}
      if filled(content("highlights-en")) {row([#strong[Key learning points:] #linebreak() #content("highlights-en")],font:latin-serif,size:10.5pt,pitch:15.6pt)}
      if meta.keywords_en_list.len()>0 {row([#strong[Key words: ]#meta.keywords_en_list.join("; ")],font:latin-serif,size:10.5pt,pitch:15.6pt)}
    }
    let graphic = {
      show figure:set figure(numbering:none)
      content("graphical-abstract")
    }
    if filled(content("graphical-abstract")) and not review {
      grid(columns:(1fr,75mm),column-gutter:10pt,align:left+top,english-summary,align(center+top,graphic))
    } else {
      english-summary
      if filled(content("graphical-abstract")) {align(center,graphic)}
    }
    pagebreak(weak:true)
  }
  row(meta.title,font:zh-strong,size:16pt,where:center,pitch:24pt,below:10pt,sticky:authors.len()>0)
  if not en-available and notes.len()>0 {footnote(numbering:_=>[],notes.join(linebreak()))}
  if authors.len()>0 {row(authors.map(a=>author(a)).join("，"),font:zh-kai,size:12pt,where:center,pitch:18pt,below:4pt)}
  for (i,u) in affiliations.enumerate() {row([#(i+1). #u],size:8pt,where:center,pitch:12pt,below:2pt)}
  if filled(content("abstract")) {row([#strong[摘　要：]#content("abstract")],size:9pt,pitch:15.6pt)}
  if filled(content("highlights")) {
    row([#strong[要　点：] #linebreak() #content("highlights")],size:9pt,pitch:15.6pt)
  }
  if meta.keywords_list.len()>0 {row([#strong[关键词：]#meta.keywords_list.join("；")],size:9pt,pitch:15.6pt)}
  let codes=()
  for (k,label) in (("clc","中图分类号"),("document_code","文献标识码"),("article_number","文章编号")){
    if filled(field(k)) {codes.push([#text(font:zh-strong)[#label：]#field(k)])}
  }
  if codes.len()>0 {row(codes.join(h(2em)),size:9pt,pitch:15.6pt,below:8pt)}
  set heading(numbering:"1.1.1")
  show heading:set text(font:zh-serif,size:10pt,weight:"regular")
  show heading.where(level:1):set text(font:zh-fangsong,size:14pt)
  show heading.where(level:2):set text(font:zh-strong,size:10pt)
  show heading:set par(first-line-indent:0pt,leading:5.6pt,spacing:5.6pt,justify:false)
  show heading:set block(above:5.6pt,below:5.6pt,sticky:true)
  set figure(numbering:"1")
  show figure:set block(above:5.6pt,below:5.6pt)
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.where(kind:table):set figure.caption(position:top)
  set figure.caption(separator:h(.75em))
  show figure.caption:set text(font:zh-serif,size:9pt)
  show figure.caption:set par(first-line-indent:0pt,leading:4pt,spacing:4pt,justify:false)
  show figure.caption:set align(center)
  show figure.caption:set block(above:3pt,below:3pt)
  show table.cell:set text(size:8pt)
  show table.cell:set par(first-line-indent:0pt,leading:4pt,spacing:4pt,justify:false)
  set math.equation(numbering:"(1)",number-align:end)
  show: oni-figures.with(translated:(image:[Fig.],table:[Table]))
  content("body")
  if named and filled(content("acknowledgements")) {
    heading(numbering:none)[致谢]
    content("acknowledgements")
  }
  if filled(content("bibliography")) {
    block(sticky:true,above:5pt,below:4pt,text(font:zh-strong,size:10.5pt)[参考文献])
    render-bib(content("bibliography"),size:8pt,leading:4pt,entry-spacing:4pt)
  }
  if filled(content("appendix")) {
    let appendix-content = content("appendix")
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
}
