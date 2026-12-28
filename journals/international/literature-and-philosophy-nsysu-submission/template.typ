#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": oni-bib-default

#let oni-template(meta: (:),slots: (:))={
  let en=meta.lang_code=="en"
  let face=if en{latin-serif}else{zh-serif}
  let leading=if en{12pt}else{6pt}
  show: oni-academic-defaults.with(continued:(i,last)=>if i>0{block({if en{[(Continued)]}else{[（續）]};v(4pt)})},repeat-caption:true)
  show: oni-figures
  let m(k)=meta.at(k,default:"")
  let both-zh=meta.lang_code!="en" and slots.at("abstract",default:none) not in (none,[],[ ],"") and slots.at("abstract-zh",default:none) not in (none,[],[ ],"")
  let s(k)=if k=="abstract" and meta.lang_code!="en" and slots.at(k,default:none) in (none,[],[ ],""){slots.at("abstract-zh",default:none)}else{slots.at(k,default:none)}
  let has(c)=c not in (none,"",[])
  let named=not meta.is_blind
  let au=if named{meta.authors}else{()}
  let tokens(c)=if has(c){str(c).split().filter(has)}else{()}
  let old=tokens(m("traditional_keys"))
  let order=tokens(m("order_keys"))
  set document(title:meta.title,author:au.map(a=>a.name))
  set page(paper:"a4",margin:25.4mm,numbering:"1",number-align:bottom+center)
  set text(font:face,size:12pt,lang:if en{"en"}else{"zh"},region:if en{none}else{"TW"},top-edge:12pt,bottom-edge:0pt)
  set par(first-line-indent:(amount:if en{0.5in}else{2em},all:true),leading:leading,spacing:leading,justify:not en)
  set footnote.entry(separator:line(length:45mm,stroke:.5pt),clearance:8pt,gap:if en{12pt}else{4pt})
  show footnote.entry:set text(font:face,size:if en{12pt}else{10pt},top-edge:if en{12pt}else{10pt},bottom-edge:0pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:if en{12pt}else{5pt},spacing:if en{12pt}else{5pt})
  let row(c,font:face,size:12pt,weight:"regular",pos:left,above:6pt,below:6pt,sticky:false,indent:0pt)=if has(c){
    block(width:100%,above:above,below:below,sticky:sticky,{
      set text(font:font,size:size,weight:weight,top-edge:size,bottom-edge:0pt)
      set par(first-line-indent:(amount:indent,all:true),leading:leading,spacing:leading,justify:pos==left and not en)
      align(pos,c)
    })
  }
  let au-info={
    for a in au{
      for u in a.at("affiliation_list",default:()){if has(u.name){[#a.name　#u.name];linebreak()}}
      if has(a.at("email",default:"")){[E-mail: #a.email];linebreak()}
    }
    if has(m("author_bio")){m("author_bio");linebreak()}
    if has(m("contact")){m("contact");linebreak()}
    if has(m("funding")){m("funding");linebreak()}
    if has(s("acknowledgements")){s("acknowledgements")}
  }
  let first-note=au.len()>0 and has(au-info)
  set footnote(numbering:n=>context{
    let previous=query(footnote).filter(f=>f.numbering=="*" and counter(footnote).at(f.location()).first() < n)
    str(calc.max(1,n - previous.len()))
  })
  row(meta.title,size:if en{12pt}else{18pt},weight:"bold",pos:center,above:16pt,below:16pt,sticky:true)
  if au.len()>0{row([#au.map(a=>a.name).join("　")#if first-note{footnote(numbering:"*",au-info)}],size:if en{12pt}else{14pt},pos:center,above:8pt,below:16pt,sticky:true)}
  if has(s("abstract")){
    row(if en{[Abstract]}else{[提　要]},size:if en{12pt}else{14pt},weight:"bold",pos:center,above:12pt,below:8pt,sticky:true)
    row(s("abstract"),indent:if en{0pt}else{2em})
    if both-zh{row([另填的中文摘要仍保留於原稿，請合併至主摘要後提交。])}
  }
  if meta.keywords_list.len()>0{row([#strong(if en{[Keywords: ]}else{[關鍵詞：]})#meta.keywords_list.join(if en{"; "}else{"、"})])}
  let fmt(..v)={
    let n=v.pos()
    let patterns=("一、","（一）","1.","（1）","a)")
    numbering(patterns.at(calc.min(n.len() - 1,4)),n.last())
  }
  set heading(numbering:if en{none}else{fmt})
  show heading:set text(font:face,size:if en{12pt}else{14pt},weight:"bold")
  show heading.where(level:1):set text(size:if en{12pt}else{16pt})
  show heading.where(level:1):set align(center)
  show heading.where(level:3):set text(size:12pt)
  show heading.where(level:4).or(heading.where(level:5)).or(heading.where(level:6)).or(heading.where(level:7)).or(heading.where(level:8)).or(heading.where(level:9)):set text(size:12pt)
  show heading:set par(first-line-indent:0pt,justify:false)
  show heading:set block(width:100%,above:12pt,below:12pt,sticky:true)
  show quote.where(block:true):it=>block(width:100%,inset:(left:if en{.5in}else{3em}),above:6pt,below:6pt,{
    set text(font:if en{latin-serif}else{zh-kai},size:12pt)
    set par(first-line-indent:0pt,leading:leading,spacing:leading)
    it.body
  })
  set figure(numbering:"1",gap:4pt)
  show figure:set block(above:6pt,below:6pt)
  show figure.where(kind:image):set figure(supplement:if en{[Figure]}else{[圖]})
  show figure.where(kind:table):set figure(supplement:if en{[Table]}else{[表]})
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.where(kind:table):set figure.caption(position:top)
  set figure.caption(separator:h(.5em))
  show figure.caption:c=>block(width:100%,sticky:c.position==top,{
    set text(size:if en{12pt}else{11pt})
    set par(first-line-indent:0pt,leading:if en{12pt}else{5pt},spacing:if en{12pt}else{5pt},justify:false)
    align(center,c)
    if c.position==top{v(4pt)}
  })
  set table(align:(x,y)=>if y==0{center+top}else{left+top})
  show table.cell:set text(size:if en{12pt}else{10pt})
  show table.cell:set par(first-line-indent:0pt,leading:if en{12pt}else{5pt},spacing:if en{12pt}else{5pt},justify:false)
  set math.equation(numbering:"(1)",supplement:if en{[Equation]}else{[式]})
  s("body")
  if has(s("appendix")){ context {
    let saved-headings = counter(heading).get()
    let saved-images = counter(figure.where(kind: image)).get().first()
    let saved-tables = counter(figure.where(kind: table)).get().first()
    let saved-equations = counter(math.equation).get().first()
    let app-label = if en { [Appendix] } else { [附錄] }
    let app = s("appendix")
    let app-number(..args) = {
      let ns = args.pos()
      if ns.len() == 1 { [#app-label #numbering("A", ns.first())] } else { numbering("A.1", ..ns) }
    }
    let app-item-number(n) = [#numbering("A", calc.max(1, counter(heading).get().at(0, default: 1)))#n]
    set heading(numbering: app-number, supplement: app-label)
    counter(heading).update(0)
    counter(figure.where(kind: image)).update(0)
    counter(figure.where(kind: table)).update(0)
    counter(math.equation).update(0)
    show heading.where(level: 1): h => {
      counter(figure.where(kind: image)).update(0)
      counter(figure.where(kind: table)).update(0)
      counter(math.equation).update(0)
      h
    }
    show figure.where(kind: image): set figure(numbering: app-item-number)
    show figure.where(kind: table): set figure(numbering: app-item-number)
    show math.equation.where(block: true): set math.equation(numbering: n => [(#app-item-number(n))])
    let children = app.at("children", default: (app,))
    if not children.any(h => h.func() == heading and h.depth == 1) {
      heading(numbering: none, [#app-label A])
      counter(heading).update(1)
    }
    app
    counter(figure.where(kind: image)).update(saved-images)
    counter(figure.where(kind: table)).update(saved-tables)
    counter(math.equation).update(saved-equations)
    counter(heading).update(saved-headings)
  } }
  if has(s("figures")){s("figures")}
  if has(s("tables")){s("tables")}
  if has(s("notes")){s("notes")}
  let manual=s("bib_manual")
  if en and slots.bib_entries.any(e=>e.label!=none){
    row([References],font:latin-serif,size:16pt,weight:"bold",pos:center,sticky:true)
    if has(manual){manual}
    oni-bib-default(mode:"hanging",entries:slots.bib_entries,hanging-indent:2em,leading:6pt,entry-spacing:6pt)
  }else if en{
    if has(manual){footnote(manual)}
  }else{
    let entries=s("bib_entries")
    let all=if entries==none{()}else{entries.map(e=>{let copy=e;copy.insert("label",none);copy})}
    let is-old(e)=e.type=="classic" or e.key in old or e.id in old
    let trad=all.filter(is-old)
    let near=all.filter(e=>not is-old(e))
    let sorted-es(es)=if order.len()==0{es.sorted(key:e=>e.order)}else{es.sorted(key:e=>{
      let i=order.position(x=>x==e.key or x==e.id)
      if i==none{(1,e.order)}else{(0,i)}
    })}
    let bib-group(items)=if items.len()>0{
      oni-bib-default(mode:"hanging",entries:sorted-es(items),hanging-indent:2em,leading:6pt,entry-spacing:6pt)
    }
    if all.len()>0 or has(manual){
      pagebreak(weak:true)
      row([徵引書目],size:16pt,weight:"bold",pos:center,sticky:true)
      if has(manual){manual}
      if slots.bib_entries.any(e=>e.label!=none){
        oni-bib-default(mode:"hanging",entries:slots.bib_entries,hanging-indent:2em,leading:6pt,entry-spacing:6pt)
      }else{
      if trad.len()>0{row([〔傳統文獻〕],size:14pt,weight:"bold",sticky:true);bib-group(trad)}
      if near.len()>0{
        row([〔近人論著〕],size:14pt,weight:"bold",sticky:true)
        bib-group(near.filter(e=>e.lang=="zh"))
        bib-group(near.filter(e=>e.lang=="ja"))
        bib-group(near.filter(e=>e.lang!="zh" and e.lang!="ja"))
      }
      }
    }
    if has(s("selected-bibliography")){
      row([Selected Bibliography],font:latin-serif,size:14pt,weight:"bold",pos:center,above:16pt,below:10pt,sticky:true)
      set text(font:latin-serif,size:12pt)
      set par(first-line-indent:0pt,hanging-indent:2em,leading:6pt,spacing:6pt)
      s("selected-bibliography")
    }
    if has(m("title_en")) or has(s("abstract-en")) or meta.keywords_en_list.len()>0 or au.any(oni-a => oni-a.at("name_en", default: "") not in (none, "")){
      pagebreak(weak:true)
      row(m("title_en"),font:latin-serif,size:16pt,weight:"bold",pos:center,sticky:true)
      if au.any(oni-a => oni-a.at("name_en", default: "") not in (none, "")){
        row(au.map(oni-a => oni-a.at("name_en", default: "")).filter(oni-name => oni-name not in (none, "")).join(", "),font:latin-serif,size:14pt,pos:center)
      }
      if has(s("abstract-en")){row([Abstract],font:latin-serif,size:14pt,pos:center,sticky:true);row(s("abstract-en"),font:latin-serif)}
      if meta.keywords_en_list.len()>0{row([#strong[Keywords: ]#meta.keywords_en_list.join("; ")],font:latin-serif)}
    }
  }
  if en and (has(m("title_zh")) or has(s("abstract-zh")) or has(m("keywords_zh"))){
    pagebreak(weak:true)
    row(oni-passage("zh-TW",m("title_zh")),size:14pt,weight:"bold",pos:center,sticky:true)
    if has(s("abstract-zh")){row(oni-passage("zh-TW",[提　要]),size:12pt,weight:"bold",pos:center,sticky:true);row(oni-passage("zh-TW",s("abstract-zh")))}
    if has(m("keywords_zh")){row(oni-passage("zh-TW",[#strong[關鍵詞：]#m("keywords_zh")]))}
  }
}
