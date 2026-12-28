#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta:(:),slots:(:))={
  show: oni-academic-defaults.with(continued:(i,last)=>if i==0 {none}else{[表#counter(figure.where(kind:table)).display()（续）]})
  set footnote(numbering: page-footnotes("①"))
  show: oni-figures
  let field(k)=meta.at(k,default:"")
  let slot(k)=slots.at(k,default:none)
  let has(v)=v not in (none,"",[],[ ])
  let named=not meta.is_blind
  let people=if named {meta.authors}else{()}
  let addresses=people.map(a=>a.affiliation_list).flatten()
  let units=addresses.map(x=>x.name).filter(has).dedup()
  let names(en:false)=people.map(a=>if en and has(a.at("name_en",default:"")) {a.name_en}else{a.name}).join(if en {", "}else{"，"})
  let units-text(en:false)=units.enumerate().map(((i,u))=>{
    let tr=addresses.find(a=>a.name==u and has(a.at("name_en",default:"")))
    if en and tr!=none {tr.name_en}else{u}
  }).join(if en {"; "}else{"；"})
  set document(title:meta.title,author:people.map(a=>a.name))
  set page(paper:"a4",margin:(top:25mm,bottom:25mm,left:25mm,right:25mm),numbering:"1",number-align:bottom+center)
  set text(font:zh-serif,lang:"zh",size:12pt,top-edge:12pt,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:6pt,spacing:6pt,justify:true)
  let row(c,size:12pt,font:zh-serif,weight:"regular",pos:left,above:0pt,below:6pt,sticky:false)=block(width:100%,above:above,below:below,sticky:sticky,{
    set text(font:font,size:size,weight:weight,top-edge:size,bottom-edge:0pt)
    set par(first-line-indent:0pt,leading:5pt,spacing:5pt,justify:pos==left)
    align(pos,c)
  })
  // Separate author-information sheet for the non-anonymous editorial submission.
  let personal=("author_bio","corresponding_bio","contact_address","contact_phone","contact_email")
  if named and (people.len()>0 or personal.any(k=>has(field(k)))) {
    row([作者信息],size:18pt,font:zh-strong,weight:"bold",pos:center,below:18pt)
    row(meta.title,weight:"bold",below:12pt)
    if has(field("title_en")) {row(field("title_en"),font:latin-serif,weight:"bold",below:10pt)}
    if people.len()>0 {
      for a in people {
        row([#strong[姓名：]#a.name #if has(a.at("name_en",default:"")) {[（#a.name_en）]}])
        if a.affiliation_list.len()>0 {row([#strong[工作单位：]#a.affiliation_list.map(u=>u.name).filter(has).join("；")])}
      }
    }
    for (k,label) in (("author_bio","作者简介"),("corresponding_bio","通讯作者简介"),("contact_address","通信地址"),("contact_phone","联系电话"),("contact_email","电子邮箱")) {
      if has(field(k)) {row([#strong[#label：]#field(k)],below:9pt)}
    }
    pagebreak()
  }
  
  set footnote.entry(separator:line(length:30%,stroke:.4pt),clearance:7pt,gap:3pt,indent:0pt)
  show footnote.entry:set text(font:zh-serif,size:9pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:4pt,justify:true)
  row(meta.title,font:zh-strong,size:18pt,weight:"bold",pos:center,below:12pt,sticky:true)
  if people.len()>0 {row(names(),size:12pt,pos:center,sticky:true)}
  if units.len()>0 {row([（#units-text()）],size:10.5pt,pos:center)}
  if has(slot("abstract")) {row([#strong[摘要：]#slot("abstract")],size:10.5pt)}
  if meta.keywords_list.len()>0 {row([#strong[关键词：]#meta.keywords_list.join("；")],size:10.5pt)}
  let codes=()
  if has(field("classification")) {codes.push([中图分类号：#field("classification")])}
  if has(field("document_code")) {codes.push([文献标志码：#field("document_code")])}
  if codes.len()>0 {row(codes.join("　"),size:10pt)}
  if named and (has(field("received_date")) or has(field("funding"))) {
    let info=block(width:100%,{
      if has(field("received_date")) {row([收稿日期：#field("received_date")],size:9pt,below:3pt)}
      if has(field("funding")) {row([基金项目：#field("funding")],size:9pt,below:3pt)}
    })
    context {
      if measure(info,width:160mm).height<=100pt {place(bottom,float:true,clearance:8pt,{line(length:30%,stroke:.4pt);info})}
      else {info}
    }
  }
  set heading(numbering:(..args)=>{
    let n=args.pos()
    if n.len()==1 {numbering("一、",n.last())}
    else if n.len()==2 {numbering("（一）",n.last())}
    else if n.len()==3 {numbering("1.",n.last())}
    else {numbering("（1）",n.last())}
  },supplement:[节])
  show heading:set block(above:9pt,below:6pt,sticky:true)
  show heading:set par(first-line-indent:0pt,justify:false)
  show heading:set text(font:zh-serif,size:12pt,weight:"regular")
  show heading.where(level:1):set text(font:zh-strong,weight:"bold")
  show heading.where(level:2):set text(weight:"bold")
  set figure(numbering:"1",gap:4pt)
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.where(kind:table):set figure.caption(position:top)
  set figure.caption(separator:h(.5em))
  show figure.caption:set text(font:zh-strong,size:10pt,weight:"regular")
  show figure.caption:set par(first-line-indent:0pt,leading:4pt,justify:false)
  show figure.caption:set align(center)
  show figure:set block(above:8pt,below:8pt)
  set table(align:left+top)
  show table.cell:set text(size:10.5pt)
  show table.cell:set par(first-line-indent:0pt,leading:4pt,spacing:4pt,justify:false)
  set math.equation(numbering:"(1)",supplement:[式])
  slot("body")
  if has(slot("appendix")) {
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
  if named and has(slot("acknowledgements")) {row([致谢：#slot("acknowledgements")],above:8pt)}
  let manual=slot("bib_manual")
  let refs=slot("bibliography")
  if has(refs) {
    row([参考文献：],font:zh-strong,size:12pt,weight:"bold",above:10pt,sticky:true)
    render-bib(refs,size:10.5pt,leading:5pt,entry-spacing:5pt)
  }
  let english=has(field("title_en")) or has(slot("abstract-en")) or meta.keywords_en_list.len()>0
  if english {
    if has(field("title_en")) {row(field("title_en"),font:latin-serif,size:14pt,weight:"bold",pos:center,above:12pt,sticky:true)}
    if people.len()>0 {row(names(en:true),font:latin-serif,pos:center,sticky:true)}
    if units.len()>0 {row([(#units-text(en:true))],font:latin-serif,size:10.5pt,pos:center)}
    if has(slot("abstract-en")) {row([#strong[Abstract: ]#slot("abstract-en")],font:latin-serif,size:11pt)}
    if meta.keywords_en_list.len()>0 {row([#strong[Keywords: ]#meta.keywords_en_list.join("; ")],font:latin-serif,size:11pt)}
  }
}
