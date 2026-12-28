#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": oni-bib-default

#let oni-template(meta: (:), slots: (:)) = {
  let m(k)=meta.at(k,default:"")
  let s(k)=slots.at(k,default:none)
  let has(x)=x not in (none,"",[])
  let english=meta.lang_code.starts-with("en")
  let signed=m("manuscript_stage")=="accepted" and not meta.is_blind
  let authors=if signed{meta.authors}else{()}
  let face=if english{latin-serif}else{zh-serif}
  show: oni-academic-defaults.with(continued:(i,last)=>if i>0{block({align(center,if english{[(Continued)]}else{[（續）]});v(4pt)})},repeat-caption:true)
  show: oni-figures
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:30mm,numbering:none)
  set text(font:face,size:12pt,lang:if english{"en"}else{"zh"},region:if english{"US"}else{"TW"},top-edge:12pt,bottom-edge:0pt)
  set par(first-line-indent:(amount:if english{2em}else{2em},all:true),leading:6pt,spacing:6pt,justify:false)
  set footnote(numbering:"1")
  set footnote.entry(separator:line(length:40mm,stroke:.5pt),gap:4pt,clearance:8pt)
  show footnote.entry:set text(size:10pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:5pt,spacing:5pt)
  let row(c,font:none,size:12pt,weight:"regular",pos:left,above:6pt,below:6pt,sticky:false)=if has(c){
    block(width:100%,above:above,below:below,sticky:sticky,{
      set text(font:font) if font!=none
      set text(size:size,weight:weight,top-edge:size,bottom-edge:0pt)
      set par(first-line-indent:0pt,leading:6pt,spacing:6pt,justify:false)
      align(pos,c)
    })
  }
  let contact={
    for a in authors{
      let units=a.at("affiliation_list",default:()).map(u=>u.name).filter(has)
      if units.len()>0{[#a.name#if english{[: ]}else{[：]}#units.join(if english{"; "}else{"；"})];parbreak()}
    }
    if has(m("contact")){m("contact");parbreak()}
    else{
      let first=authors.find(a=>has(a.at("email",default:"")))
      if first!=none{[#first.name, E-mail: #first.email];parbreak()}
    }
    if has(m("funding")){m("funding");parbreak()}
    if has(s("acknowledgements")){s("acknowledgements")}
  }
  let front-title(title,abstract,keys,en:false,translated:false)={
    let font=if en{latin-serif}else{none}
    if has(title){row(title,font:font,size:18pt,weight:"bold",pos:center,above:16pt,below:12pt,sticky:true)}
    if authors.len()>0{
      let names=authors.map(a=>if en and has(a.at("name_en",default:"")){a.name_en}else{a.name})
      if translated{
        for a in authors{
          let n=if en and has(a.at("name_en",default:"")){a.name_en}else{a.name}
          row(n,font:font,size:12pt,pos:center,above:6pt,below:2pt,sticky:true)
          let units=a.at("affiliation_list",default:()).map(u=>if en and has(u.at("name_en",default:"")){u.name_en}else{u.name}).filter(has)
          for u in units{row(u,font:font,size:11pt,pos:center,above:0pt,below:3pt)}
        }
      }else{
        row([#if en{names.join(", ",last:" and ")}else{names.join("．")}#if has(contact){footnote(numbering:"*",contact)}],font:font,size:13pt,pos:center,above:6pt,below:12pt,sticky:true)
      }
    }
    if has(abstract){
      block(width:100%,inset:(left:1.5em,right:1.5em),above:8pt,below:8pt,{
        row(abstract,font:font)
      })
    }
    if has(keys){row([#strong[#if en{[Keywords: ]}else{[關鍵詞：]}]#keys],font:font,above:8pt,below:3pt)}
    if has(m("jel")){row([#strong[#if en{[JEL classification: ]}else{[JEL 分類代號：]}]#m("jel")],font:font,above:0pt,below:6pt)}
  }
  let mainkeys=meta.keywords_list.join(if english{", "}else{"、"})
  front-title(meta.title,s("abstract"),mainkeys,en:english)
  pagebreak(weak:true)
  set page(numbering:"1",number-align:bottom+center)
  counter(page).update(1)
  counter(footnote).update(0)
  set heading(numbering:(..ns)=>{
    let n=ns.pos()
    n.map(str).join(".")
  })
  show heading:set text(font:if english{latin-serif}else{zh-strong},size:12pt,weight:"bold")
  show heading.where(level:1):set text(size:14pt)
  show heading.where(level:1):set align(left)
  show heading:set par(first-line-indent:0pt,justify:false)
  show heading:set block(width:100%,above:9pt,below:9pt,sticky:true)
  set figure(numbering:"1",gap:4pt)
  show figure:set block(above:9pt,below:9pt)
  show figure.where(kind:image):set figure(supplement:if english{[Figure]}else{[圖]})
  show figure.where(kind:table):set figure(supplement:if english{[Table]}else{[表]})
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.where(kind:table):set figure.caption(position:top)
  set figure.caption(separator:[: ])
  show figure.caption:c=>block(width:100%,sticky:c.position==top,{
    set text(size:11pt)
    set par(first-line-indent:0pt,leading:5pt,spacing:5pt,justify:false)
    align(center,c)
    if c.position==top{v(4pt)}
  })
  set table(align:center+top)
  show table.cell:set text(size:11pt)
  show table.cell:set par(first-line-indent:0pt,leading:5pt,spacing:5pt,justify:false)
  set math.equation(numbering:"(1)",supplement:if english{[Equation]}else{[式]})
  if has(s("body")){s("body")}
  if has(s("notes")){s("notes")}
  if has(s("appendix")){
    {
      let app-heads(c)={
        if c.func()==heading and c.at("depth",default:c.at("level",default:1))==1{1}
        else if c.has("children"){c.children.fold(0,(total,child)=>total+app-heads(child))}
        else if c.has("body"){app-heads(c.body)}
        else if c.has("child"){app-heads(c.child)}
        else{0}
      }
      let count=app-heads(s("appendix"))
      counter(heading).update(0)
      set heading(supplement: if english{[Appendix]}else{[附錄]}, numbering:(..ns)=>{
        let n=ns.pos()
        if n.len()==1{let name=if english{"Appendix"}else{"附錄"};if count>1{name+" "+str(n.first())}else{name}}
        else{n.map(str).join(".")}
      })
      if count == 0 { heading(numbering:none, if english{[Appendix]}else{[附錄]}) }
      s("appendix")
    }
  }
  let manual=s("bib_manual")
  let all=slots.at("bib_entries",default:())
  if has(manual) or all.len()>0{
    heading(numbering:none)[#if english{[References]}else{[參考文獻]}]
    if has(manual){manual}
    if all.len()>0{
      let ordered=all.filter(e=>e.lang in ("zh","ja"))+all.filter(e=>e.lang not in ("zh","ja"))
      oni-bib-default(mode:"hanging",entries:ordered,hanging-indent:2em,leading:6pt,entry-spacing:6pt)
    }
  }
  let tail-title=if english{m("chinese_title")}else{m("title_en")}
  let tail-keys=if english{m("chinese_keywords")}else{meta.keywords_en_list.join(", ")}
  let tail-abstract=if english{m("chinese_abstract")}else{s("abstract-en")}
  if has(tail-title) or has(tail-keys) or has(tail-abstract){
    pagebreak(weak:true)
    if english{oni-passage("zh-TW",front-title(tail-title,tail-abstract,tail-keys,translated:true))}
    else{front-title(tail-title,tail-abstract,tail-keys,en:true,translated:true)}
  }
}
