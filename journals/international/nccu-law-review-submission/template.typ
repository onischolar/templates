#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": oni-bib-default

#let oni-template(meta: (:),slots: (:))={
  let en=meta.lang_code=="en"
  show: oni-academic-defaults.with(continued:(i,last)=>if i>0{block({if en{[(Continued)]}else{[（續）]};v(4pt)})},repeat-caption:true)
  show: oni-caption-en-above
  let m(k)=meta.at(k,default:"")
  let s(k)=slots.at(k,default:none)
  let has(x)=x not in (none,"",[])
  let label(zh,en-text)=if en{en-text}else{zh}
  let authors=if meta.is_blind{()}else{meta.authors}
  let face=if en{latin-serif}else{zh-serif}
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:25.4mm,numbering:"1",number-align:bottom+center)
  set text(font:face,size:12pt,lang:if en{"en"}else{"zh"},region:if en{"US"}else{"TW"},top-edge:12pt,bottom-edge:0pt)
  set par(first-line-indent:(amount:if en{.5in}else{2em},all:true),leading:6pt,spacing:6pt,justify:not en)
  let author-details={
    for a in authors{
      for u in a.at("affiliation_list",default:()){if has(u.name){[#a.name　#u.name];linebreak()}}
      if has(a.at("email",default:"")){a.email;linebreak()}
    }
    for k in ("author_bio","contact","funding","corresponding","author_contributions"){if has(m(k)){m(k);linebreak()}}
  }
  let star=authors.len()>0 and has(author-details)
  set footnote(numbering:n=>str(calc.max(1,n - int(star))))
  set footnote.entry(separator:line(length:42mm,stroke:.5pt),clearance:8pt,gap:3pt)
  show footnote.entry:set text(size:10pt,top-edge:10pt,bottom-edge:0pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:5pt,spacing:5pt)
  let row(c,font:face,size:12pt,weight:"regular",pos:left,above:6pt,below:6pt,sticky:false)=if has(c){
    block(width:100%,above:above,below:below,sticky:sticky,{
      set text(font:font,size:size,weight:weight,top-edge:size,bottom-edge:0pt)
      set par(first-line-indent:0pt,leading:6pt,spacing:6pt,justify:pos==left and not en)
      align(pos,c)
    })
  }
  if has(m("article_type")){row(m("article_type"),size:10pt,pos:left)}
  row(meta.title,size:18pt,weight:"bold",pos:center,above:12pt,below:14pt,sticky:true)
  if authors.len()>0{
    row([#authors.map(a=>a.name).join(h(1em))#if star{footnote(numbering:"*",author-details)}],weight:"bold",pos:center,sticky:true)
  }
  if has(s("abstract")){row([#strong(label([摘要：],[Abstract:])) #s("abstract")],size:11pt)}
  if meta.keywords_list.len()>0{row([#strong(label([關鍵詞：],[Keywords:])) #meta.keywords_list.join(if en{", "}else{"、"})],size:11pt)}
  set heading(numbering:(..v)=>{
    let n=v.pos()
    let pats=("壹、","一、","（一）","1.","（1）")
    if en{n.map(str).join(".")}else{numbering(pats.at(calc.min(n.len()-1,4)),n.last()).replace("贰","貳").replace("叁","參").replace("陆","陸")}
  })
  show heading:set text(font:if en{latin-serif}else{zh-strong},weight:"bold",size:12pt)
  show heading.where(level:1):set text(size:14pt)
  show heading:set par(first-line-indent:0pt,justify:false)
  show heading:set block(width:100%,above:9pt,below:9pt,sticky:true)
  set figure(numbering:"1",gap:4pt)
  show figure:set block(above:6pt,below:6pt)
  show figure.where(kind:image):set figure(supplement:label([圖],[Figure]))
  show figure.where(kind:table):set figure(supplement:label([表],[Table]))
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.where(kind:table):set figure.caption(position:top)
  set figure.caption(separator:h(.5em))
  show figure.caption:c=>block(width:100%,sticky:c.position==top,{
    set text(size:10pt)
    set par(first-line-indent:0pt,leading:5pt,spacing:5pt,justify:false)
    align(center,c)
    if c.position==top{v(4pt)}
  })
  set table(align:(x,y)=>if y==0{center+top}else{left+top})
  show table.cell:set text(size:10.5pt)
  show table.cell:set par(first-line-indent:0pt,leading:5pt,spacing:5pt,justify:false)
  set math.equation(numbering:"(1)",supplement:label([式],[Equation]))
  s("body")
  if has(s("appendix")){heading(numbering:none)[#label([附錄],[Appendix])];s("appendix")}
  if has(s("figures")){s("figures")}
  if has(s("tables")){s("tables")}
  if not meta.is_blind and has(s("acknowledgements")){row([#strong(label([致謝：],[Acknowledgments:])) #s("acknowledgements")])}
  let entries=slots.at("bib_entries",default:())
  let manual=s("bib_manual")
  let order=if has(m("order_keys")){m("order_keys").split().filter(has)}else{()}
  let arranged(es)=if order.len()==0{es}else{es.sorted(key:e=>{
    let i=order.position(k=>k==e.key or k==e.id)
    if i==none{(1,e.index)}else{(0,i)}
  })}
  if entries.len()>0 or has(manual){
    heading(numbering:none)[#label([參考文獻],[References])]
    if has(manual){manual}
    for lang in ("zh","ja","en","de","fr"){
      let es=arranged(entries.filter(e=>e.lang==lang))
      if es.len()>0{oni-bib-default(mode:"hanging",entries:es,hanging-indent:2em,leading:6pt,entry-spacing:6pt)}
    }
    let other=arranged(entries.filter(e=>e.lang not in ("zh","ja","en","de","fr")))
    if other.len()>0{oni-bib-default(mode:"hanging",entries:other,hanging-indent:2em,leading:6pt,entry-spacing:6pt)}
  }
  let secondary-title=if en{m("title_zh")}else{m("title_en")}
  let secondary-abstract=if en{s("abstract-zh")}else{s("abstract-en")}
  let secondary-keywords=if en{m("keywords_zh")}else{meta.keywords_en_list.join("; ")}
  if has(secondary-title) or has(secondary-abstract) or has(secondary-keywords){
    pagebreak(weak:true)
    row(if en{oni-passage("zh-TW",secondary-title)}else{secondary-title},font:if en{zh-serif}else{latin-serif},size:16pt,weight:"bold",pos:center,sticky:true)
    if authors.len()>0{
      let names=if en{authors.map(a=>a.name)}else{authors.map(a=>a.at("name_en",default:"")).filter(has)}
      if names.len()>0{row(names.join(h(1em)),font:if en{zh-serif}else{latin-serif},pos:center)}
    }
    if has(secondary-abstract){row([#strong(if en{[摘要：]}else{[Abstract:]}) #secondary-abstract],font:if en{zh-serif}else{latin-serif})}
    if has(secondary-keywords){row([#strong(if en{[關鍵詞：]}else{[Key Words:]}) #secondary-keywords],font:if en{zh-serif}else{latin-serif})}
  }
}
