#import "/__oni__/prelude.typ": *

#let oni-template(meta: (:),slots: (:))={
  let render-appendix(doc, appendix-label: "附录") = context {
    let saved-headings = counter(heading).get()
    let saved-images = counter(figure.where(kind: image)).get().first()
    let saved-tables = counter(figure.where(kind: table)).get().first()
    let saved-equations = counter(math.equation).get().first()
    if doc in (none, [], [ ]) { return }
    counter(heading).update(0)
    set heading(numbering: (..args) => {
      let ns = args.pos()
      if ns.len() == 1 { appendix-label + " " + numbering("A", ns.first()) }
      else { numbering("A.1", ..ns) }
    }, supplement: text(appendix-label))
    let part(run) = if run.len() > 0 { context {
      let letter = numbering("A", calc.max(1, counter(heading).get().first()))
      let num(n) = letter + str(n)
      show figure.where(kind: image): set figure(numbering: num)
      show figure.where(kind: table): set figure(numbering: num)
      set math.equation(numbering: n => "(" + num(n) + ")", supplement: [式])
      run.join()
    }}
    let items = if doc.func() == [].func() { doc.children } else { (doc,) }
    let run = ()
    if not items.any(it => it.func() == heading and it.depth == 1) {
      heading[ ]
      counter(figure.where(kind: image)).update(0)
      counter(figure.where(kind: table)).update(0)
      counter(math.equation).update(0)
    }
    for it in items {
      if it.func() == heading and it.depth == 1 {
        part(run)
        run = ()
        counter(figure.where(kind: image)).update(0)
        counter(figure.where(kind: table)).update(0)
        counter(math.equation).update(0)
        it
      } else { run.push(it) }
    }
    part(run)
    counter(figure.where(kind: image)).update(saved-images)
    counter(figure.where(kind: table)).update(saved-tables)
    counter(math.equation).update(saved-equations)
    counter(heading).update(saved-headings)
  }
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
  set footnote(numbering:"1")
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
  row(meta.title,size:18pt,weight:"bold",pos:center,above:12pt,below:14pt,sticky:true)
  if not en and has(m("title_en")){row(m("title_en"),font:latin-serif,size:14pt,weight:"bold",pos:center,sticky:true)}
  for a in authors{
    row(a.name,size:12pt,weight:"bold",pos:center,sticky:true)
    if not en and has(a.at("name_en",default:"")){row(a.name_en,font:latin-serif,size:11pt,pos:center)}
    for u in a.at("affiliation_list",default:()){
      if has(u.name){row(u.name,size:11pt,pos:center,above:1pt,below:1pt)}
      if not en and has(u.at("name_en",default:"")){row(u.name_en,font:latin-serif,size:10pt,pos:center,above:1pt,below:1pt)}
    }
    if has(a.at("orcid",default:"")){row([ORCID: #a.orcid],size:10pt,pos:center)}
    if has(a.at("email",default:"")){row(a.email,font:latin-serif,size:10pt,pos:center)}
  }
  if authors.len()>0{
    if has(m("institution_info")){row(m("institution_info"),size:10pt,pos:center)}
    if has(m("corresponding")){row([#label([通訊作者：],[Corresponding author:]) #m("corresponding")],size:10pt)}
    if has(m("contact")){row(m("contact"),size:10pt)}
  }
  if has(s("abstract")){row([#strong(label([摘要：],[Abstract:])) #s("abstract")],size:11pt)}
  if meta.keywords_list.len()>0{row([#strong(label([關鍵詞：],[Keywords:])) #meta.keywords_list.join(if en{", "}else{"、"})],size:11pt)}
  if not en and has(s("abstract-en")){row([#strong[Abstract:] #s("abstract-en")],font:latin-serif,size:11pt)}
  if not en and meta.keywords_en_list.len()>0{row([#strong[Key Terms:] #meta.keywords_en_list.join("; ")],font:latin-serif,size:11pt)}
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
  if not meta.is_blind{
    if has(s("acknowledgements")){row([#strong(label([致謝：],[Acknowledgments:])) #s("acknowledgements")])}
    for (k,lab) in (("funding",label([研究經費：],[Funding:])),("author_contributions",label([作者貢獻：],[Author contributions:])),("conflicts",label([利益衝突：],[Competing interests:])),("ethics",label([研究倫理：],[Research ethics:]))){
      if has(m(k)){row([#strong(lab) #m(k)])}
    }
  }
  if meta.is_blind and has(m("conflicts_blind")){row([#strong(label([利益衝突：],[Competing interests:])) #m("conflicts_blind")])}
  let ai=if meta.is_blind{m("ai_disclosure_blind")}else{m("ai_disclosure")}
  if has(ai){row([#strong(label([AI使用說明：],[AI disclosure:])) #ai])}
  if has(s("bibliography")){heading(numbering:none)[#label([參考文獻],[References])];s("bibliography")}
  if has(s("appendix")){render-appendix(s("appendix"), appendix-label: if en{"Appendix"}else{"附錄"})}
  if has(s("figures")){s("figures")}
  if has(s("tables")){s("tables")}
}
