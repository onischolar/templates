#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": oni-bib-default

#let oni-template(meta: (:),slots: (:))={
  let render-appendix(doc, appendix-label: "附錄") = context {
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
  show: oni-figures
  let m(k)=meta.at(k,default:"")
  let both-zh=meta.lang_code!="en" and slots.at("abstract",default:none) not in (none,[],[ ],"") and slots.at("abstract-zh",default:none) not in (none,[],[ ],"")
  let s(k)=if k=="abstract" and meta.lang_code!="en" and slots.at(k,default:none) in (none,[],[ ],""){slots.at("abstract-zh",default:none)}else{slots.at(k,default:none)}
  let has(c)=c not in (none,"",[])
  let named=not meta.is_blind
  let au=if named{meta.authors}else{()}
  let face=if en{latin-serif}else{zh-kai}
  let lead=if en{12pt}else{7pt}
  let tokens(c)=if has(c){str(c).split().filter(has)}else{()}
  let old=tokens(m("traditional_keys"))
  let sort-keys=tokens(m("order_keys"))
  set document(title:meta.title,author:au.map(a=>a.name))
  set page(paper:"a4",margin:28mm,numbering:"–1–",number-align:bottom+center,header:context{
    if counter(page).get().first()>1{
      set text(font:if en{latin-serif}else{zh-kai},size:9pt)
      align(if calc.odd(counter(page).get().first()){right}else{left},[美術史研究集刊])
      align(if calc.odd(counter(page).get().first()){right}else{left},line(length:38mm,stroke:.4pt))
    }
  })
  set text(font:face,size:12pt,lang:if en{"en"}else{"zh"},region:if en{none}else{"TW"},top-edge:12pt,bottom-edge:0pt)
  set par(first-line-indent:(amount:if en{.5in}else{2em},all:true),leading:lead,spacing:lead,justify:not en)
  set footnote.entry(separator:line(length:100%,stroke:.5pt),clearance:8pt,gap:4pt)
  show footnote.entry:set text(font:face,size:10pt,top-edge:10pt,bottom-edge:0pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:5pt,spacing:5pt)
  show footnote.entry:it=>if en{it}else{show super:x=>x.body;it}
  let row(c,font:face,size:12pt,weight:"regular",pos:left,above:6pt,below:6pt,sticky:false,indent:0pt)=if has(c){
    block(width:100%,above:above,below:below,sticky:sticky,{
      set text(font:font,size:size,weight:weight,top-edge:size,bottom-edge:0pt)
      set par(first-line-indent:(amount:indent,all:true),leading:lead,spacing:lead,justify:not en and pos==left)
      align(pos,c)
    })
  }
  let who={
    for a in au{
      for u in a.at("affiliation_list",default:()){if has(u.name){[#a.name　#u.name];linebreak()}}
      if has(a.at("email",default:"")){[E-mail: #a.email];linebreak()}
    }
    if has(m("author_bio")){m("author_bio");linebreak()}
    if has(m("contact")){m("contact");linebreak()}
    if has(m("funding")){m("funding");linebreak()}
    if has(s("acknowledgements")){s("acknowledgements")}
  }
  let star=au.len()>0 and has(who)
  set footnote(numbering:n=>{
    let local=calc.max(1,n - if star{1}else{0})
    if en{str(local)}else if local<=50{numbering("①",local)}else{str(local)}
  })
  row(meta.title,size:if en{18pt}else{21pt},weight:if en{"bold"}else{"regular"},pos:center,above:28pt,below:28pt,sticky:true)
  if au.len()>0{row([#au.map(a=>a.name).join(if en{", "}else{"　"})#if star{footnote(numbering:"*",who)}],size:15pt,pos:center,above:12pt,below:20pt,sticky:true)}
  if has(s("abstract")){
    row([#strong(if en{[Abstract: ]}else{[【摘要】]})#s("abstract")],font:if en{latin-serif}else{zh-serif},size:if en{12pt}else{10.5pt},above:10pt)
    if both-zh{row([另填的中文摘要仍保留於原稿，請合併至主摘要後提交。],size:10.5pt)}
  }
  if meta.keywords_list.len()>0{row([#strong(if en{[Keywords: ]}else{[關鍵詞：]})#meta.keywords_list.join(if en{", "}else{"、"})],font:if en{latin-serif}else{zh-serif},size:10.5pt,below:18pt)}
  let fmt(..v)={
    let n=v.pos()
    let p=("一、","（一）","1.","（1）","a)")
    numbering(p.at(calc.min(n.len() - 1,4)),n.last())
  }
  set heading(numbering:if en{none}else{fmt})
  show heading:set text(font:face,size:14pt,weight:if en{"bold"}else{"regular"})
  show heading.where(level:1):set text(size:15pt)
  show heading.where(level:3):set text(size:12pt)
  show heading.where(level:4).or(heading.where(level:5)).or(heading.where(level:6)).or(heading.where(level:7)).or(heading.where(level:8)).or(heading.where(level:9)):set text(size:12pt)
  show heading:set par(first-line-indent:0pt,justify:false)
  show heading:set block(width:100%,above:12pt,below:12pt,sticky:true)
  show quote.where(block:true):it=>block(width:100%,inset:(left:2em),above:8pt,below:8pt,{
    set text(font:face,size:11pt)
    set par(first-line-indent:0pt,leading:lead,spacing:lead)
    it.body
  })
  set figure(numbering:"1",gap:4pt)
  show figure:set block(above:6pt,below:6pt)
  show figure.where(kind:image):set figure(supplement:if en{[Fig.]}else{[圖]})
  show figure.where(kind:table):set figure(supplement:if en{[Table]}else{[表]})
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.where(kind:table):set figure.caption(position:top)
  set figure.caption(separator:h(.5em))
  show figure.caption:c=>block(width:100%,sticky:c.position==top,{
    set text(font:face,size:10pt)
    set par(first-line-indent:0pt,leading:5pt,spacing:5pt,justify:false)
    align(if c.position==top{center}else{left},c)
    if c.position==top{v(4pt)}
  })
  set table(align:(x,y)=>if y==0{center+top}else{left+top})
  show table.cell:set text(size:10pt)
  show table.cell:set par(first-line-indent:0pt,leading:5pt,spacing:5pt,justify:false)
  set math.equation(numbering:"(1)",supplement:if en{[Equation]}else{[式]})
  s("body")
  if has(s("appendix")){render-appendix(s("appendix"), appendix-label: if en{"Appendix"}else{"附錄"})}
  if has(s("notes")){s("notes")}
  let entries=s("bib_entries")
  let all=if entries==none{()}else{entries.map(e=>{let copy=e;copy.insert("label",none);copy})}
  let manual=s("bib_manual")
  let is-old(e)=e.type=="classic" or e.key in old or e.id in old
  let is-web(e)=e.type in ("webpage","post","post-weblog")
  let ancient=all.filter(is-old)
  let online=all.filter(e=>not is-old(e) and is-web(e))
  let modern=all.filter(e=>not is-old(e) and not is-web(e))
  let east=modern.filter(e=>e.lang in ("zh","ja","ko")).sorted(key:e=>e.order)
  let west=modern.filter(e=>e.lang not in ("zh","ja","ko")).sorted(key:e=>e.order)
  let ordered(es)=if sort-keys.len()==0{es}else{es.sorted(key:e=>{
    let i=sort-keys.position(x=>x==e.key or x==e.id)
    if i==none{(1,e.order)}else{(0,i)}
  })}
  let bib-group(title,es)=if es.len()>0{
    row(title,weight:"bold",size:12pt,above:10pt,sticky:true)
    set text(font:face,size:11pt)
    oni-bib-default(mode:"hanging",entries:ordered(es),hanging-indent:2em,leading:6pt,entry-spacing:6pt)
  }
  if all.len()>0 or has(manual){
    pagebreak(weak:true)
    row(if en{[Bibliography]}else{[引用書目]},size:15pt,weight:if en{"bold"}else{"regular"},sticky:true)
    if has(manual){row(manual,size:11pt)}
    if slots.bib_entries.any(e=>e.label!=none){
      {set text(font:face,size:11pt);oni-bib-default(mode:"hanging",entries:slots.bib_entries,hanging-indent:2em,leading:6pt,entry-spacing:6pt)}
    }else{
      bib-group(if en{[Primary Sources]}else{[傳統文獻]},ancient)
      if modern.len()>0{
        row(if en{[Secondary Studies]}else{[近人論著]},weight:"bold",sticky:true)
        for es in (east,west){if es.len()>0{set text(font:face,size:11pt);oni-bib-default(mode:"hanging",entries:ordered(es),hanging-indent:2em,leading:6pt,entry-spacing:6pt)}}
      }
      bib-group(if en{[Online Resources]}else{[網路論文與資料庫]},online)
    }
  }
  if has(s("figures")) or has(s("tables")){
    pagebreak(weak:true)
    if has(s("figures")){s("figures")}
    if has(s("tables")){s("tables")}
  }
  if has(s("figure-sources")){
    row(if en{[Illustration Credits]}else{[圖版文獻出處]},size:14pt,weight:"bold",sticky:true)
    s("figure-sources")
  }
  let translated-title=if en{m("title_zh")}else{m("title_en")}
  let second=if en{s("abstract-zh")}else{s("abstract-en")}
  let kw=if en{m("keywords_zh")}else{meta.keywords_en_list.join(", ")}
  if has(translated-title) or has(second) or has(kw){
    pagebreak(weak:true)
    let f=if en{zh-serif}else{latin-serif}
    row(if en{oni-passage("zh-TW",translated-title)}else{translated-title},font:f,size:18pt,weight:"bold",pos:center,sticky:true,below:20pt)
    if au.len()>0{row(au.map(a=>if en{a.name}else{let n=a.at("name_en",default:"");if has(n){n}else{a.name}}).join(if en{"　"}else{", "}),font:f,size:14pt,weight:"bold",pos:center)}
    if has(second){row(if en{oni-passage("zh-TW",second)}else{second},font:f,size:12pt)}
    if has(kw){row(if en{oni-passage("zh-TW",[#strong[關鍵詞：]#kw])}else{[#strong[Keywords: ]#kw]},font:f)}
  }
}
