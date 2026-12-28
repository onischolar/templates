#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults.with(continued: (i,last) => if i == 0 {none} else {block({[（续）];v(4pt)})},repeat-caption:true)
  let get(k) = meta.at(k,default:"")
  let slot(k) = slots.at(k,default:none)
  let has(x) = x not in (none,"",[])
  let authors = if meta.is_blind {()} else {meta.authors}
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:(left:28mm,right:28mm,top:25mm,bottom:25mm),numbering:"1",number-align:bottom+center)
  set text(font:zh-serif,size:12pt,lang:"zh",top-edge:12pt,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:8pt,spacing:8pt,justify:true)
  let section(c,face:zh-serif,size:12pt,weight:"regular",pos:left,above:6pt,below:6pt,sticky:false) = if has(c){
    block(width:100%,above:above,below:below,sticky:sticky,{
      set text(font:face,size:size,weight:weight,top-edge:size,bottom-edge:0pt)
      set par(first-line-indent:0pt,leading:6pt,spacing:6pt,justify:pos==left)
      align(pos,c)
    })
  }
  section(meta.title,face:zh-strong,size:20pt,weight:"bold",pos:center,below:12pt,sticky:true)
  if authors.len()>0 {section(authors.map(a=>a.name).join("　"),size:14pt,pos:center,below:12pt,sticky:true)}
  if has(slot("abstract")){section([#strong[摘要：]#slot("abstract")],size:11pt)}
  if meta.keywords_list.len()>0 {section([#strong[关键词：]#meta.keywords_list.join("；")],size:11pt,below:10pt)}
  set heading(numbering:(..v)=>{
    let ns=v.pos()
    numbering(("一、","（一）","1.","（1）").at(calc.min(ns.len()-1,3)),ns.last())
  })
  show heading:set text(font:zh-strong,size:12pt,weight:"bold")
  show heading.where(level:1):set text(size:13pt)
  show heading:set par(first-line-indent:0pt,justify:false)
  show heading:set block(above:8pt,below:8pt,sticky:true)
  set figure(numbering:"1",gap:4pt)
  show figure:set block(above:8pt,below:8pt)
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:image):set figure.caption(position:bottom)
  set figure.caption(separator:h(.5em))
  show figure.caption:c=>block(width:100%,sticky:c.position==top,{
    set text(size:10.5pt)
    set par(first-line-indent:0pt,leading:5pt,spacing:5pt,justify:false)
    align(center,c)
    if c.position==top {v(4pt)}
  })
  set table(align:center+top)
  show table.cell:set text(size:10.5pt)
  show table.cell:set par(first-line-indent:0pt,leading:5pt,spacing:5pt,justify:false)
  set math.equation(numbering:"(1)",supplement:[式])
  slot("body")
  if has(slot("appendix")){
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
  if authors.len()>0 and has(slot("acknowledgements")){section([#strong[致谢：]#slot("acknowledgements")])}
  let manual=slot("bib_manual")
  if has(manual) or has(slot("bibliography")){
    section([参考文献],face:zh-strong,size:12pt,weight:"bold",sticky:true)
    set text(size:10.5pt)
    set par(first-line-indent:0pt,leading:5pt,spacing:5pt)
    render-bib(slot("bibliography"),leading:5pt,entry-spacing:5pt)
  }
  if has(slot("notes")){slot("notes")}
  if authors.len()>0 {
    let units=authors.map(a=>a.at("affiliation_list",default:()).map(u=>u.name).filter(has)).flatten().dedup()
    if units.len()>0 {section([（作者单位：#units.join("；")）],face:zh-kai,size:11pt,above:12pt)}
    if has(get("author_bio")){section([作者简介：#get("author_bio")],size:11pt)}
    if has(get("funding")){section([基金项目：#get("funding")],size:11pt)}
    if has(get("contact")){section([通信信息：#get("contact")],size:11pt)}
    let emails=authors.filter(a=>has(a.at("email",default:""))).map(a=>[#a.name：#a.email])
    if emails.len()>0{section([电子邮箱：#emails.join("；")],size:11pt)}
  }
  if has(get("title_en")){section(get("title_en"),face:latin-serif,size:14pt,weight:"bold",sticky:true)}
  if has(slot("abstract-en")){section([#strong[Abstract:] #slot("abstract-en")],face:latin-serif,size:11pt)}
  if meta.keywords_en_list.len()>0{section([#strong[Keywords:] #meta.keywords_en_list.join("; ")],face:latin-serif,size:11pt)}
}
