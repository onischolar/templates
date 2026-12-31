#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": oni-bib-default

#let oni-template(meta: (:),slots: (:))={
  let slots = if meta.is_blind {slots + ("ai-disclosure": slots.at("ai-disclosure-blind", default: none))} else {slots}
  let en=meta.lang_code=="en"
  let m(k)=meta.at(k,default:"")
  let s(k)=slots.at(k,default:none)
  let has(c)=c not in (none,"",[])
  let named = not meta.is_blind
  let authors=if named{meta.authors}else{()}
  let face=if en{latin-serif}else{zh-serif}
  show: oni-academic-defaults.with(continued:(i,last)=>if i>0{block({if en{[(continued)]}else{[（續）]};v(4pt)})},repeat-caption:true,table-align:left)
  show: oni-figures
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:25mm,numbering:"1",number-align:bottom+center)
  set text(font:face,size:12pt,lang:if en{"en"}else{"zh"},region:if en{none}else{"TW"},top-edge:12pt,bottom-edge:0pt)
  set par(first-line-indent:(amount:if en{.5in}else{2em},all:true),leading:2.4pt,spacing:2.4pt,justify:not en)
  set footnote.entry(separator:line(length:45mm,stroke:.5pt),clearance:8pt,gap:3pt)
  show footnote.entry:set text(font:face,size:10pt,top-edge:10pt,bottom-edge:0pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:3pt,spacing:3pt)
  let row(c,f:face,size:12pt,weight:"regular",pos:left,above:6pt,below:6pt,sticky:false,indent:0pt)=if has(c){
    block(width:100%,above:above,below:below,sticky:sticky,{
      set text(font:f,size:size,weight:weight,top-edge:size,bottom-edge:0pt)
      set par(first-line-indent:(amount:indent,all:true),leading:2.4pt,spacing:2.4pt,justify:not en and pos==left)
      align(pos,c)
    })
  }
  let identity={
    if has(m("corresponding")){if en{[Corresponding author: ]}else{[通訊作者：]};m("corresponding");linebreak()}
    if has(m("contact")){m("contact");linebreak()}
    for a in authors{if has(a.at("email",default:"")){[ #a.name: #a.email];linebreak()}}
    if has(m("funding")){m("funding");linebreak()}
    if has(m("author_bio")){m("author_bio");linebreak()}
    if has(m("position")){m("position");linebreak()}
    if has(m("title_note")){m("title_note");linebreak()}
  }
  let star=named and authors.len()>0 and has(identity)
  set footnote(numbering:n=>str(calc.max(1,n - if star{1}else{0})))
  row(meta.title,f:if en{latin-serif}else{zh-serif},size:22pt,weight:"bold",pos:center,above:14pt,below:18pt,sticky:true)
  for (i,a) in authors.enumerate(){
    let is-corr=a.name==m("corresponding") or (not has(m("corresponding")) and i==0)
    row([#a.name#if star and is-corr{footnote(numbering:"*",identity)}],f:if en{latin-serif}else{zh-kai},size:14pt,pos:center,above:8pt,below:3pt,sticky:true)
    for u in a.at("affiliation_list",default:()){
      if has(u.name){row(u.name,size:11pt,pos:center,above:0pt,below:4pt)}
    }
  }
  if star and has(m("corresponding")) and not authors.any(a=>a.name==m("corresponding")){row(footnote(numbering:"*",identity))}
  let primary-ab=if has(s("abstract")){s("abstract")}else{s(if en{"abstract-en"}else{"abstract-zh"})}
  if has(primary-ab){
    if en{row([#strong[Abstract] #primary-ab],indent:.5in,above:12pt)}
    else{row(primary-ab,indent:2em,above:12pt)}
  }
  if meta.keywords_list.len()>0{row([#strong(if en{[Keywords: ]}else{[關鍵詞：]})#meta.keywords_list.join(if en{", "}else{"、"})],below:12pt)}
  set heading(numbering:(..n)=>{
    let v=n.pos()
    if en or v.len()==1{none}else{
      let p=("一、","（一）","1.","（1）")
      numbering(p.at(calc.min(v.len() - 2,3)),v.last())
    }
  })
  show heading:set text(font:if en{latin-serif}else{zh-strong},size:12pt,weight:"bold")
  show heading.where(level:1):set text(size:16pt)
  show heading.where(level:1):set align(center)
  show heading.where(level:2):set text(size:14pt)
  show heading:set par(first-line-indent:0pt,justify:false)
  show heading:set block(width:100%,above:9pt,below:9pt,sticky:true)
  show quote.where(block:true):it=>block(width:100%,above:12pt,below:12pt,inset:(left:2em,right:2em),{
    set text(font:if en{latin-serif}else{zh-kai},size:12pt)
    set par(first-line-indent:0pt,leading:2.4pt,spacing:2.4pt)
    it.body
  })
  set figure(numbering:"1",gap:4pt)
  show figure:set block(above:6pt,below:6pt)
  show figure.where(kind:image):set figure(supplement:if en{[Figure]}else{[圖]})
  show figure.where(kind:table):set figure(supplement:if en{[Table]}else{[表]})
  set figure.caption(position:top,separator:h(.5em))
  show figure.caption:c=>block(width:100%,sticky:true,{
    set text(font:face,size:12pt,weight:"bold")
    set par(first-line-indent:0pt,leading:2.4pt,spacing:2.4pt,justify:false)
    align(left,c)
    v(4pt)
  })
  set table(align:(x,y)=>if y==0{center+top}else{left+top})
  show table.cell:set text(size:12pt)
  show table.cell:set par(first-line-indent:0pt,leading:2.4pt,spacing:2.4pt,justify:false)
  set math.equation(numbering:"(1)",supplement:if en{[Equation]}else{[式]})
  if has(s("body")){s("body")}
  if has(s("appendix")){heading(numbering:none)[#if en{[Appendix]}else{[附錄]}];s("appendix")}
  if has(s("figures")){s("figures")}
  if has(s("tables")){s("tables")}
  if has(s("notes")){s("notes")}
  if has(s("ai-disclosure")){
    row(if en{[AI Use Disclosure]}else{[AI 使用聲明]},weight:"bold",sticky:true)
    s("ai-disclosure")
  }
  if named and has(s("acknowledgements")){
    row(if en{[Acknowledgments]}else{[誌謝]},weight:"bold",sticky:true)
    s("acknowledgements")
  }
  let all=s("bib_entries")
  let entries=if all==none{()}else{all}
  let manual=s("bib_manual")
  if entries.len()>0 or has(manual){
    pagebreak(weak:true)
    row(if en{[References]}else{[參考文獻]},f:if en{latin-serif}else{zh-strong},size:16pt,weight:"bold",pos:center,sticky:true,below:12pt)
    if has(manual){row(manual)}
    let order=if has(m("order_keys")){str(m("order_keys")).split().filter(has)}else{()}
    let sorted(es)=if order.len()==0{es}else{es.sorted(key:e=>{
      let idx=order.position(x=>x==e.key or x==e.id)
      if idx==none{(1,e.order)}else{(0,idx)}
    })}
    for es in (entries.filter(e=>e.lang=="zh"),entries.filter(e=>e.lang=="ja"),entries.filter(e=>e.lang not in ("zh","ja"))){
      if es.len()>0{oni-bib-default(mode:"hanging",entries:sorted(es),hanging-indent:2em,leading:2.4pt,entry-spacing:2.4pt)}
    }
  }
  let translated-title=if en{m("title_zh")}else{m("title_en")}
  let translated=if en{s("abstract-zh")}else{s("abstract-en")}
  let kw=if en{m("keywords_zh")}else{meta.keywords_en_list.join(", ")}
  if has(translated-title) or has(translated) or has(kw){
    pagebreak(weak:true)
    let f=if en{zh-serif}else{latin-serif}
    let local(c)=if en{oni-passage("zh-TW",c)}else{c}
    row(local(translated-title),f:f,size:19pt,weight:"bold",pos:center,above:12pt,below:16pt,sticky:true)
    if authors.len()>0{
      for a in authors{
        let n=if en{a.name}else{a.at("name_en",default:"")}
        row(local(if has(n){n}else{a.name}),f:f,size:13pt,pos:center,above:6pt,below:2pt,sticky:true)
        for u in a.at("affiliation_list",default:()){
          let v=if en{u.name}else{u.at("name_en",default:"")}
          if has(v){row(local(v),f:f,size:11pt,pos:center,above:0pt,below:3pt)}
        }
      }
    }
    if has(translated){row(local(translated),f:f,indent:if en{2em}else{.5in})}
    if has(kw){row(local([#strong(if en{[關鍵詞：]}else{[Keywords: ]})#kw]),f:f)}
  }
  if has(s("abstract")) and has(s(if en {"abstract-en"} else {"abstract-zh"})) and s("abstract")!=s(if en {"abstract-en"} else {"abstract-zh"}) {
    block(width:100%,text(style:"italic",if en {"Both English abstract fields contain text. The other version is retained in your manuscript. Clear the main abstract field to use it."}
      else if meta.at("lang",default:"zh-CN")=="zh-TW" {"兩個中文摘要欄都有內容。目前使用主摘要；若要改用中文專用欄，請清空主摘要。"}
      else {"两个中文摘要栏都有内容。当前使用主摘要；如需改用中文专用栏，请清空主摘要。"}))
  }
}
