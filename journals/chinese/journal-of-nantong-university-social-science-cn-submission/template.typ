#import "/__oni__/prelude.typ": *

#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  set footnote(numbering: page-footnotes("①"))
  let available(x) = x not in (none, "", [], [ ])
  let val(k) = meta.at(k, default: "")
  let part(k) = slots.at(k, default: none)
  let authors = if meta.is_blind { () } else { meta.authors }
  let records = authors.map(a=>a.at("affiliation_list",default:())).flatten()
  let unit-set = records.map(a=>a.name).filter(available).dedup()
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:(x:25mm,y:26mm),numbering:"1",number-align:bottom+center)
  set text(font:zh-serif,size:12pt,lang:"zh",top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:6pt,spacing:6pt,justify:true)
  
  show footnote.entry:set text(size:9pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:4pt,spacing:4pt,justify:false)
  let note-row(v,font:zh-serif,size:11pt,weight:"regular",position:left,after:5pt,keep:false)=block(width:100%,sticky:keep,below:after,{
    set text(font:font,size:size,weight:weight)
    set par(first-line-indent:0pt,leading:5pt,spacing:5pt,justify:position==left)
    align(position,v)
  })
  let names(en:false)=authors.map(a=>{
    let b=a.at("name_en",default:"")
    if en and available(b){b}else{a.name}
    let ix=a.at("affiliation_list",default:()).map(o=>o.name).filter(n=>n in unit-set).dedup()
    if unit-set.len()>1 and ix.len()>0{super(ix.map(n=>str(unit-set.position(x=>x==n)+1)).join(","))}
  }).join(if en{", "}else{"，"})
  let org-lines(en:false)={
    let out=()
    for (i,n) in unit-set.enumerate(){
      let org=records.find(x=>x.name==n and available(x.at("name_en",default:"")))
      let value=if en{if org!=none{org.name_en}}else{n}
      if available(value){out.push(if unit-set.len()>1{[#(i+1). #value]}else{value})}
    }
    if out.len()>0{[(#out.join(if en{"; "}else{"；"}))]}
  }
  if available(meta.title){note-row(meta.title,font:zh-strong,size:19pt,weight:"bold",position:center,after:9pt,keep:available(val("subtitle")) or authors.len()>0)}
  if available(val("subtitle")){note-row([——#val("subtitle")],size:14pt,position:center,keep:authors.len()>0)}
  if authors.len()>0{
    note-row(names(),size:12pt,position:center,keep:available(org-lines()))
    if available(org-lines()){note-row(org-lines(),size:10pt,position:center,after:8pt)}
  }
  if available(part("abstract")) { note-row([#strong[摘要：]#part("abstract")]) }
  if meta.keywords_list.len()>0{note-row([#strong[关键词：]#meta.keywords_list.join("；")])}
  if available(val("clc")){note-row([#strong[中图分类号：]#val("clc")],size:10pt)}
  if not meta.is_blind {
    for (k,l) in (("funding","基金项目："),("author_bio","作者简介："),("corresponding_info","通信作者："),("contact_address","联系方式：")){
      if available(val(k)){note-row([#strong[#l]#val(k)],size:10pt,after:3pt)}
    }
  }
  set heading(numbering:(..ns)=>{
    let n=ns.pos()
    if n.len()==1{numbering("一、",n.last())}
    else if n.len()==2{[（#numbering("一",n.last())）]}
    else if n.len()==3{numbering("1.",n.last())}
    else if n.len()==4{[（#n.last()）]}
    else{numbering("①",n.last())}
  })
  show heading:set text(font:zh-strong,size:12pt)
  show heading.where(level:1):set text(size:14pt)
  show heading:set par(first-line-indent:0pt,leading:6pt,spacing:6pt,justify:false)
  show heading:set block(above:8pt,below:6pt,sticky:true)
  show heading:set align(left)
  show ref:it=>if it.element!=none and it.element.func()==heading and it.element.numbering==none{link(it.target,it.element.body)}else{it}
  set figure(numbering:"1")
  show figure:set block(above:7pt,below:7pt)
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表],gap:4pt)
  set figure.caption(separator:h(2em))
  show figure.caption:set text(font:zh-serif,size:9pt)
  show figure.caption:set par(first-line-indent:0pt,leading:4pt,spacing:4pt,justify:false)
  show table.cell:set text(size:9pt)
  show table.cell:set par(first-line-indent:0pt,leading:4pt,spacing:4pt,justify:false)
  show:oni-figures.with(layout:p=>{
    p.words
    if p.kind==table{
      block(width:100%,sticky:true,below:7pt,align(center,p.captions))
      align(center,p.body)
    }else{
      align(center,p.body)
      align(center,p.captions)
    }
    if p.note!=none{block(width:100%,above:4pt,align(left,text(size:9pt,p.note)))}
    p.footnotes
  })
  set math.equation(numbering:"(1)",number-align:end)
  if available(part("body")){part("body")}
  if available(part("appendix")){
    let appendix-content = part("appendix")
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
  if not meta.is_blind and available(part("acknowledgements")){heading(numbering:none)[致谢];part("acknowledgements")}
  // Citations use page footnotes. Preserve only explicitly supplied supplemental bibliography.
  if available(part("bib_manual")){heading(numbering:none)[补充文献];part("bib_manual")}
  if available(val("title_en")) or available(part("abstract-en")) or meta.keywords_en_list.len()>0{
    if available(val("title_en")){note-row(val("title_en"),font:latin-serif,size:15pt,weight:"bold",position:center,keep:available(val("subtitle_en")) or authors.len()>0)}
    if available(val("subtitle_en")){note-row([—#val("subtitle_en")],font:latin-serif,size:12pt,position:center,keep:authors.len()>0)}
    if authors.len()>0{
      note-row(names(en:true),font:latin-serif,size:11pt,position:center,keep:available(org-lines(en:true)))
      if available(org-lines(en:true)){note-row(org-lines(en:true),font:latin-serif,size:10pt,position:center)}
    }
    if available(part("abstract-en")){note-row([#strong[Abstract: ]#part("abstract-en")],font:latin-serif)}
    if meta.keywords_en_list.len()>0{note-row([#strong[Keywords: ]#meta.keywords_en_list.join("; ")],font:latin-serif)}
  }
}
