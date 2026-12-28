#import "/__oni__/prelude.typ": *

#let oni-template(meta:(:),slots:(:))={
  show: oni-academic-defaults
  set footnote(numbering: page-footnotes("①"))
  show: oni-figures
  let m(k)=meta.at(k,default:"")
  let s(k)=slots.at(k,default:none)
  let has(v)=v not in (none,"",[],[ ])
  let signed=not meta.is_blind
  let contributors=if signed {meta.authors}else{()}
  let units=contributors.map(a=>a.affiliation_list).flatten().map(u=>u.name).filter(has).dedup()
  set document(title:meta.title,author:contributors.map(a=>a.name))
  set page(paper:"a4",margin:(x:30mm,y:25mm),numbering:"1",number-align:center+bottom)
  set text(font:zh-serif,lang:"zh",size:12pt,top-edge:12pt,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:12pt,spacing:12pt,justify:true)
  let mark(n)=if n<=50 {numbering("①",calc.max(1,n))}else{[(#n)]}
  set footnote.entry(separator:line(length:35%,stroke:.4pt),clearance:7pt,gap:4pt,indent:0pt)
  show footnote.entry:set text(font:zh-serif,size:10.5pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:5pt,spacing:5pt,justify:false)
  let line(c,font:zh-serif,size:12pt,weight:"regular",pos:left,above:0pt,below:7pt,sticky:false)=block(width:100%,above:above,below:below,sticky:sticky,{
    set text(font:font,size:size,weight:weight,top-edge:size,bottom-edge:0pt)
    set par(first-line-indent:0pt,leading:12pt,spacing:12pt,justify:pos==left)
    align(pos,c)
  })
  line(meta.title,font:zh-strong,size:20pt,pos:center,below:12pt,sticky:true)
  if has(m("subtitle")) {line([——#m("subtitle")],font:zh-kai,size:16pt,pos:center,below:10pt,sticky:true)}
  if contributors.len()>0 {line(contributors.map(a=>a.name).join("　"),font:zh-kai,size:14pt,pos:center,below:10pt,sticky:true)}
  if has(s("abstract")) {line([#text(font:zh-strong)[内容提要：]#s("abstract")],font:zh-serif,size:12pt)}
  if meta.keywords_list.len()>0 {line([#text(font:zh-strong)[关键词：]#meta.keywords_list.join("；")],font:zh-serif,size:12pt)}
  set heading(numbering:(..args)=>{
    let n=args.pos()
    if n.len()==1 {numbering("一、",n.last())}
    else if n.len()==2 {numbering("（一）",n.last())}
    else if n.len()==3 {numbering("1.",n.last())}
    else {numbering("（1）",n.last())}
  },supplement:[节])
  show heading:set text(font:zh-strong,size:12pt)
  show heading.where(level:1):set text(size:14pt)
  show heading:set par(first-line-indent:0pt,justify:false)
  show heading:set block(above:12pt,below:12pt,sticky:true)
  set figure(numbering:"1",gap:6pt)
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表],gap:6pt)
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.where(kind:table):set figure.caption(position:top)
  set figure.caption(separator:h(.5em))
  show figure.caption:set text(font:zh-strong,size:10.5pt)
  show figure.caption:set par(first-line-indent:0pt,leading:5pt,justify:false)
  show figure.caption:set align(center)
  show figure:set block(above:7pt,below:7pt)
  set table(align:left+top)
  show table.cell:set text(font:zh-serif,size:10.5pt)
  show table.cell:set par(first-line-indent:0pt,leading:5pt,spacing:5pt,justify:false)
  set math.equation(numbering:"(1)",supplement:[式])
  s("body")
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
  if signed and has(s("acknowledgements")) {line([致谢：#s("acknowledgements")],size:11pt)}
  if has(s("bib_manual")) {line([补充文献],font:zh-strong,size:11pt,above:8pt,sticky:true); s("bib_manual")}
  if has(m("title_en")) or has(s("abstract-en")) or meta.keywords_en_list.len()>0 {
    if has(m("title_en")) {line(m("title_en"),font:latin-serif,size:15pt,weight:"bold",pos:center,above:10pt,sticky:true)}
    if has(s("abstract-en")) {line([*Abstract:* #s("abstract-en")],font:latin-serif,size:11pt)}
    if meta.keywords_en_list.len()>0 {line([*Keywords:* #meta.keywords_en_list.join("; ")],font:latin-serif,size:11pt)}
  }
  if signed and (contributors.len()>0 or ("funding","author_bio","author_position","postal_contact","contact_phone","corresponding_info").any(k=>has(m(k)))) {
    line([作者信息],font:zh-strong,size:12pt,above:11pt,sticky:true)
    if contributors.len()>0 {line([作者：#contributors.map(a=>a.name).join("，")],size:11pt)}
    if units.len()>0 {line([工作单位：#units.join("；")],size:11pt)}
    for (k,l) in (("author_bio","作者简介"),("author_position","职务职称"),("postal_contact","通信地址"),("contact_phone","联系电话"),("corresponding_info","通信作者")) {
      if has(m(k)) {line([#l：#m(k)],size:11pt)}
    }
    let emails=contributors.filter(a=>has(a.at("email",default:""))).map(a=>[#a.name：#a.email])
    if emails.len()>0 {line([电子邮箱：#emails.join("；")],size:11pt)}
    if has(m("funding")) {line([基金项目：#m("funding")],size:11pt)}
  }
}
