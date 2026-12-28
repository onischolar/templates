#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta:(:),slots:(:))={
  show: oni-academic-defaults
  set footnote(numbering: page-footnotes("①"))
  show: oni-figures
  let param(k)=meta.at(k,default:"")
  let slot(k)=slots.at(k,default:none)
  let present(x)=x not in (none,"",[],[ ])
  let named=not meta.is_blind
  let people=if named {meta.authors}else{()}
  set document(title:meta.title,author:people.map(a=>a.name))
  set page(paper:"a4",margin:25mm,numbering:"1",number-align:bottom+center)
  set text(font:zh-serif,lang:"zh",size:12pt,top-edge:12pt,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:6pt,spacing:6pt,justify:true)
  let row(c,size:12pt,font:zh-serif,weight:"regular",pos:left,above:0pt,below:6pt,sticky:false)=block(width:100%,above:above,below:below,sticky:sticky,{
    set text(font:font,size:size,weight:weight,top-edge:size,bottom-edge:0pt)
    set par(first-line-indent:0pt,leading:6pt,spacing:6pt,justify:pos==left)
    align(pos,c)
  })
  set footnote.entry(separator:line(length:30%,stroke:.4pt),clearance:7pt,gap:3pt,indent:0pt)
  show footnote.entry:set text(font:zh-serif,size:9pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:4pt,justify:true)
  row(meta.title,size:18pt,font:zh-strong,weight:"bold",pos:center,below:12pt,sticky:true)
  if present(slot("abstract")) {row([*内容提要：*#slot("abstract")],size:10.5pt)}
  if meta.keywords_list.len()>0 {row([*关键词：*#meta.keywords_list.join("；")],size:10.5pt,below:9pt)}
  set heading(numbering:(..a)=>{
    let n=a.pos()
    if n.len()==1 {numbering("一、",n.last())}
    else if n.len()==2 {numbering("（一）",n.last())}
    else if n.len()==3 {numbering("1.",n.last())}
    else {numbering("（1）",n.last())}
  },supplement:[节])
  show heading:set text(font:zh-strong,weight:"bold",size:12pt)
  show heading:set par(first-line-indent:0pt,justify:false)
  show heading:set block(above:6pt,below:6pt,sticky:true)
  show heading.where(level:1):set text(size:14pt)
  set figure(numbering:"1",gap:4pt)
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:image):set figure.caption(position:bottom)
  set figure.caption(separator:h(.5em))
  show figure.caption:set text(font:zh-serif,size:10.5pt)
  show figure.caption:set par(first-line-indent:0pt,leading:4.5pt,justify:false)
  show figure.caption:set align(center)
  show figure:set block(above:6pt,below:6pt)
  set table(align:left+top)
  show table.cell:set text(size:10.5pt)
  show table.cell:set par(first-line-indent:0pt,leading:4.5pt,spacing:4.5pt,justify:false)
  set math.equation(numbering:"(1)",supplement:[式])
  slot("body")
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
  let manual=slot("bib_manual")
  let references=slot("bibliography")
  if present(references) {
    row([参考文献],font:zh-strong,weight:"bold",above:6pt,sticky:true)
    render-bib(references,size:10.5pt,leading:4.5pt,entry-spacing:4.5pt)
  }
  if present(slot("abstract-long")) {
    row([中文长摘要],font:zh-strong,weight:"bold",above:8pt,sticky:true)
    row(slot("abstract-long"))
  }
  if present(param("title_en")) {row(param("title_en"),size:14pt,font:latin-serif,weight:"bold",pos:center,above:8pt,sticky:true)}
  if present(slot("abstract-en")) {row([*Abstract:* #slot("abstract-en")],font:latin-serif)}
  if meta.keywords_en_list.len()>0 {row([*Keywords:* #meta.keywords_en_list.join("; ")],font:latin-serif)}
  let private=("funding","author_bio","corresponding_bio","contact_address","contact_email","contact_phone")
  if named and (people.len()>0 or private.any(k=>present(param(k))) or present(slot("submission-declaration")) or present(slot("acknowledgements"))) {
    pagebreak(weak:true)
    set page(numbering:none)
    row([作者信息及投稿附件],size:18pt,font:zh-strong,weight:"bold",pos:center,below:12pt)
    row(meta.title,weight:"bold",below:9pt)
    if present(param("title_en")) {row(param("title_en"),font:latin-serif,weight:"bold")}
    for a in people {
      row([#strong[#a.name]#if present(a.at("name_en",default:"")) {[　#a.name_en]}],sticky:true)
      let org=a.affiliation_list.map(u=>u.name).filter(present).dedup()
      let en-org=a.affiliation_list.map(u=>u.at("name_en",default:"")).filter(present).dedup()
      if org.len()>0 {row(org.join("；"))}
      if en-org.len()>0 {row(en-org.join("; "),font:latin-serif)}
      if present(a.at("email",default:"")) {row(a.email,font:latin-serif)}
    }
    for (k,tag) in (("funding","基金项目"),("author_bio","作者简介"),("corresponding_bio","通信作者"),("contact_address","通信地址"),("contact_phone","联系电话"),("contact_email","电子邮箱")) {
      if present(param(k)) {row([#strong[#tag：]#param(k)])}
    }
    if present(slot("acknowledgements")) {row([*致谢：*#slot("acknowledgements")])}
    if present(slot("submission-declaration")) {
      row([作者承诺书],size:14pt,font:zh-strong,weight:"bold",sticky:true,above:9pt)
      slot("submission-declaration")
    }
  }
}
