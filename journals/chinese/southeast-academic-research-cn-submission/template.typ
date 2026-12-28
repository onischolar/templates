#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta:(:),slots:(:))={
  show: oni-academic-defaults
  show: oni-figures
  let m(k)=meta.at(k,default:"")
  let v(k)=slots.at(k,default:none)
  let filled(x)=x not in (none,"",[],[ ])
  let named=not meta.is_blind
  let authors=if named {meta.authors}else{()}
  let aff=authors.map(a=>a.affiliation_list).flatten()
  let institutions=aff.map(a=>a.name).filter(filled).dedup()
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:(top:25mm,bottom:25mm,left:28mm,right:28mm),numbering:"1",number-align:bottom+center)
  set text(font:zh-serif,lang:"zh",size:12pt,top-edge:12pt,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:7pt,spacing:7pt,justify:true)
  set footnote(numbering:"①")
  show footnote.entry:set text(font:zh-serif,size:10pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:4pt,spacing:4pt,justify:true)
  let row(body,size:12pt,font:zh-serif,weight:"regular",alignment:left,above:0pt,below:7pt,sticky:false)=block(width:100%,above:above,below:below,sticky:sticky,{
    set text(font:font,size:size,weight:weight,top-edge:size,bottom-edge:0pt)
    set par(first-line-indent:0pt,leading:6pt,spacing:6pt,justify:alignment==left)
    align(alignment,body)
  })
  row(meta.title,size:18pt,font:zh-strong,weight:"bold",alignment:center,below:13pt,sticky:true)
  if filled(v("abstract")) {row([#text(font:zh-strong,weight:"bold")[摘 要：]#v("abstract")],font:zh-kai)}
  if meta.keywords_list.len()>0 {row([#text(font:zh-strong,weight:"bold")[关键词：]#meta.keywords_list.join("；")],font:zh-kai)}
  set heading(numbering:(..ns)=>{
    let nums=ns.pos()
    let n=nums.last()
    if nums.len()==1 {numbering("一、",n)}
    else if nums.len()==2 {numbering("（一）",n)}
    else if nums.len()==3 {numbering("1.",n)}
    else {numbering("（1）",n)}
  },supplement:[节])
  show heading:set text(font:zh-strong,size:12pt,weight:"bold")
  show heading:set par(first-line-indent:0pt,justify:false)
  show heading:set block(sticky:true,above:9.5pt,below:9.5pt)
  show heading.where(level:1):set text(size:14pt)
  set figure(numbering:"1",gap:4pt)
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.where(kind:table):set figure.caption(position:top)
  set figure.caption(separator:h(.5em))
  show figure.caption:set text(size:10.5pt,weight:"regular")
  show figure.caption:set par(first-line-indent:0pt,leading:4pt,spacing:4pt,justify:false)
  show figure.caption:set align(center)
  show figure:set block(above:7pt,below:7pt)
  set table(align:left+top)
  show table.cell:set text(size:10.5pt)
  show table.cell:set par(first-line-indent:0pt,leading:4pt,spacing:4pt,justify:false)
  set math.equation(numbering:"(1)",supplement:[式],number-align:right)
  v("body")
  if filled(v("appendix")) {
    let appendix-content = v("appendix")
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
  if named and filled(v("acknowledgements")) {row([致谢：#v("acknowledgements")])}
  let manual=v("bib_manual")
  let refs=v("bibliography")
  if filled(refs) {
    row([参考文献：],font:zh-strong,weight:"bold",above:9pt,sticky:true)
    render-bib(refs,size:10.5pt,leading:5.5pt,entry-spacing:5.5pt)
  }
  if filled(m("title_en")) {row(m("title_en"),size:14pt,font:latin-serif,weight:"bold",alignment:center,above:12pt,sticky:true)}
  if filled(v("abstract-en")) {row([#strong[Abstract: ]#v("abstract-en")],font:latin-serif,size:11pt)}
  if meta.keywords_en_list.len()>0 {row([#strong[Keywords: ]#meta.keywords_en_list.join("; ")],font:latin-serif,size:11pt)}
  if named and (authors.len()>0 or ("author_bio","funding","contact_phone","contact_email","postal_contact").any(k=>filled(m(k)))) {
    row([作者信息],font:zh-strong,weight:"bold",above:12pt,sticky:true)
    if authors.len()>0 {
      for a in authors {
        let unit=a.affiliation_list.map(u=>u.name).filter(filled).dedup().join("；")
        row([#a.name#if filled(a.at("name_en",default:"")) {[(#a.name_en)]}#if filled(unit) {[，#unit]}#if filled(a.at("email",default:"")) {[，#a.email]}],size:11pt)
      }
    }
    if filled(m("author_bio")) {row([作者简介：#m("author_bio")],size:11pt)}
    if filled(m("funding")) {row([基金项目：#m("funding")],size:11pt)}
    if filled(m("contact_phone")) {row([联系电话：#m("contact_phone")],size:11pt)}
    if filled(m("contact_email")) {row([电子邮箱：#m("contact_email")],size:11pt)}
    if filled(m("postal_contact")) {row([通信地址：#m("postal_contact")],size:11pt)}
  }
}
