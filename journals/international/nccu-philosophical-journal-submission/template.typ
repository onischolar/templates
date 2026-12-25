#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": oni-bib-default

#let oni-template(meta: (:),slots: (:))={
  let en=meta.lang_code=="en"
  show: oni-academic-defaults.with(continued:(i,last)=>if i>0{block({if en{[(Continued)]}else{[（續）]};v(4pt)})},repeat-caption:true)
  show: body => if en{body}else{oni-caption-en-above(body)}
  let m(k)=meta.at(k,default:"")
  let s(k)=slots.at(k,default:none)
  let has(x)=x not in (none,"",[],[ ])
  let label(zh,en-text)=if en{en-text}else{zh}
  let authors=if meta.is_blind{()}else{meta.authors}
  let face=if en{latin-serif}else{zh-serif}
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:25.4mm,numbering:"1",number-align:bottom+center)
  set text(font:face,size:12pt,lang:if en{"en"}else{"zh"},region:if en{"US"}else{"TW"},top-edge:12pt,bottom-edge:0pt)
  set par(first-line-indent:(amount:if en{.5in}else{2em},all:true),leading:if en{2pt}else{6pt},spacing:if en{2pt}else{6pt},justify:not en)
  let star-text=if not meta.is_blind{
    if has(m("funding")){m("funding");linebreak()}
    if has(s("acknowledgements")){s("acknowledgements")}
  }else{none}
  let star=has(star-text)
  set footnote(numbering:n=>str(calc.max(1,n - int(star))))
  set footnote.entry(separator:line(length:42mm,stroke:.5pt),clearance:8pt,gap:3pt)
  show footnote.entry:set text(font:if en{latin-serif}else{zh-kai},size:8pt,top-edge:8pt,bottom-edge:0pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:3pt,spacing:3pt)
  let row(c,font:face,size:12pt,weight:"regular",pos:left,above:6pt,below:6pt,sticky:false)=if has(c){
    block(width:100%,above:above,below:below,sticky:sticky,{
      set text(font:font,size:size,weight:weight,top-edge:size,bottom-edge:0pt)
      set par(first-line-indent:0pt,leading:6pt,spacing:6pt,justify:pos==left and not en)
      align(pos,c)
    })
  }
  let body-present=has(s("body")) or has(s("appendix")) or slots.at("bib_entries",default:()).len()>0 or has(s("bib_manual")) or has(s("figures")) or has(s("tables"))
  let cover(title,abstract,keywords,english:false,secondary:false)={
    let front-face=if english{latin-serif}else{zh-serif}
    row([#title#if star and not secondary and not body-present{footnote(numbering:"*",star-text)}],font:if english{latin-sans}else{zh-serif},size:18pt,weight:if english{"regular"}else{"bold"},pos:center,above:12pt,below:14pt,sticky:true)
    for a in authors{
      let name=if english{let e=a.at("name_en",default:"");if has(e){e}else if not secondary{a.name}else{""}}else{a.name}
      if has(name){row(name,font:front-face,weight:"bold",size:12pt,pos:center,sticky:true)}
      for u in a.at("affiliation_list",default:()){
        let unit=if english{let e=u.at("name_en",default:"");if has(e){e}else if not secondary{u.name}else{""}}else{u.name}
        if has(unit){row(unit,font:front-face,size:10.5pt,pos:center,above:2pt,below:2pt)}
      }
      if has(a.at("email",default:"")){row([E-mail: #a.email],font:latin-serif,size:10pt,pos:center)}
    }
    if authors.len()>0{
      if has(m("author_bio")){row(m("author_bio"),size:10.5pt,pos:center)}
      if has(m("contact")){row(m("contact"),size:10.5pt,pos:center)}
    }
    if has(abstract){row(if english{[Abstract]}else{[摘要]},font:front-face,weight:"bold",size:13pt,pos:center,sticky:true);row(abstract,font:if english{latin-serif}else{zh-kai})}
    if has(keywords){row([#strong(if english{[Keywords: ]}else{[關鍵詞：]})#keywords],font:front-face,weight:"regular")}
  }
  cover(meta.title,s("abstract"),meta.keywords_list.join(if en{", "}else{"、"}),english:en)
  if body-present{
    pagebreak(weak:true)
    row([#meta.title#if star{footnote(numbering:"*",star-text)}],font:if en{latin-sans}else{zh-serif},size:18pt,weight:if en{"regular"}else{"bold"},pos:center,sticky:true)
  }
  set heading(numbering:(..v)=>{
    let n=v.pos()
    let pats=("壹、","一、","（一）","1.","（1）","a.","（a）")
    if en{let formats=("I.","A.","(A)","1.","(1)","a.","(a)","i.","(i)");numbering(formats.at(calc.min(n.len()-1,8)),n.last())}else{numbering(pats.at(calc.min(n.len()-1,6)),n.last()).replace("贰","貳").replace("叁","參").replace("陆","陸")}
  })
  show heading:set text(font:if en{latin-serif}else{zh-strong},weight:"bold",size:12pt)
  show heading.where(level:1):set text(size:14pt)
  show heading:set par(first-line-indent:0pt,justify:false)
  show heading:set block(width:100%,above:9pt,below:9pt,sticky:true)
  show quote.where(block:true):set block(inset:(left:3em,right:2em),above:8pt,below:8pt)
  set figure(numbering:if en{"1"}else{"一"},gap:4pt)
  show figure:set block(above:6pt,below:6pt)
  show figure.where(kind:image):set figure(supplement:label([圖],[Figure]))
  show figure.where(kind:table):set figure(supplement:label([表],[Table]))
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.where(kind:table):set figure.caption(position:if en{bottom}else{top})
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
  let entries=slots.at("bib_entries",default:())
  let manual=s("bib_manual")
  let order=if has(m("order_keys")){m("order_keys").split().filter(has)}else{()}
  let arranged(es)=if order.len()==0{es}else{es.sorted(key:e=>{
    let i=order.position(k=>k==e.key or k==e.id)
    if i==none{(1,e.index)}else{(0,i)}
  })}
  let classics=if has(m("traditional_keys")){m("traditional_keys").split().filter(has)}else{()}
  let ancient(e)=e.type=="classic" or e.key in classics or e.id in classics
  if entries.len()>0 or has(manual){
    heading(numbering:none)[#label([參考文獻],[References])]
    if has(manual){manual}
    let old=arranged(entries.filter(ancient))
    let modern=entries.filter(e=>not ancient(e))
    if old.len()>0{row(label([古籍],[Classical sources]),weight:"bold",sticky:true);oni-bib-default(mode:"hanging",entries:old,hanging-indent:2.19em,leading:6pt,entry-spacing:6pt)}
    let es=arranged(modern.filter(e=>e.lang=="zh"))+arranged(modern.filter(e=>e.lang!="zh"))
    if es.len()>0{oni-bib-default(mode:"hanging",entries:es,hanging-indent:2.19em,leading:6pt,entry-spacing:6pt)}
  }
  let secondary-title=if en{m("title_zh")}else{m("title_en")}
  let secondary-abstract=if en{s("abstract-zh")}else{s("abstract-en")}
  let secondary-keywords=if en{m("keywords_zh")}else{meta.keywords_en_list.join("; ")}
  if has(secondary-title) or has(secondary-abstract) or has(secondary-keywords){
    pagebreak(weak:true)
    cover(secondary-title,secondary-abstract,secondary-keywords,english:not en,secondary:true)
  }
}
