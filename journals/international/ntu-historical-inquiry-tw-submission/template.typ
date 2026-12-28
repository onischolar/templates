#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": oni-bib-default

#let oni-template(meta: (:),slots: (:))={
  let en=meta.lang_code=="en"
  show: oni-academic-defaults.with(continued:(i,last)=>if i>0{block({if en{[(Continued)]}else{[（續）]};v(4pt)})},repeat-caption:true)
  show: oni-figures
  let m(k)=meta.at(k,default:"")
  let both-zh=meta.lang_code!="en" and slots.at("abstract",default:none) not in (none,[],[ ],"") and slots.at("abstract-zh",default:none) not in (none,[],[ ],"")
  let s(k)=if k=="abstract" and meta.lang_code!="en" and slots.at(k,default:none) in (none,[],[ ],""){slots.at("abstract-zh",default:none)}else{slots.at(k,default:none)}
  let has(c)=c not in (none,"",[])
  let au=if meta.is_blind{()}else{meta.authors}
  let face=if en{latin-serif}else{zh-serif}
  let bsize=if en{12pt}else{11pt}
  let lead=if en{12pt}else{7pt}
  let tokens(x)=if has(x){str(x).split().filter(has)}else{()}
  let primary=tokens(m("traditional_keys"))
  let ord=tokens(m("order_keys"))
  set document(title:meta.title,author:au.map(a=>a.name))
  set page(paper:"a4",margin:(left:120.5pt,right:120.5pt,top:155.95pt,bottom:147.4pt),header-ascent:8pt,header:context{
    let p=counter(page).get().first()
    if p>1{
      set text(font:face,size:9pt)
      if calc.odd(p){grid(columns:(1fr,auto),column-gutter:10pt,align:(left,right),if has(m("running_title")){m("running_title")}else{meta.title},str(p))}else{grid(columns:(auto,1fr),column-gutter:10pt,align:(left,right),str(p),au.map(a=>a.name).join("、"))}
    }
  })
  set text(font:face,size:bsize,lang:if en{"en"}else{"zh"},region:if en{none}else{"TW"},top-edge:bsize,bottom-edge:0pt)
  set par(first-line-indent:(amount:if en{.5in}else{2em},all:true),leading:lead,spacing:lead,justify:not en)
  set footnote.entry(separator:line(length:38mm,stroke:.5pt),clearance:8pt,gap:3pt)
  show footnote.entry:set text(font:face,size:9pt,top-edge:9pt,bottom-edge:0pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:5pt,spacing:5pt)
  let row(c,font:face,size:bsize,weight:"regular",pos:left,above:5pt,below:5pt,sticky:false,indent:0pt)=if has(c){
    block(width:100%,above:above,below:below,sticky:sticky,{
      set text(font:font,size:size,weight:weight,top-edge:size,bottom-edge:0pt)
      set par(first-line-indent:(amount:indent,all:true),leading:lead,spacing:lead,justify:not en and pos==left)
      align(pos,c)
    })
  }
  let info={
    for a in au{
      for u in a.at("affiliation_list",default:()){if has(u.name){[#a.name　#u.name];linebreak()}}
      if has(a.at("email",default:"")){[E-mail: #a.email];linebreak()}
    }
    if has(m("author_bio")){m("author_bio");linebreak()}
    if has(m("contact")){m("contact");linebreak()}
    if has(m("funding")){m("funding");linebreak()}
    if has(s("acknowledgements")){s("acknowledgements")}
  }
  let has-author-note=au.len()>0 and has(info)
  set footnote(numbering:n=>str(calc.max(1,n - if has-author-note{1}else{0})))
  row(meta.title,font:if en{latin-serif}else{zh-kai},size:if en{16pt}else{21pt},pos:center,above:12pt,below:18pt,sticky:true)
  if au.len()>0{
    row([#au.map(a=>a.name).join("　")#if has(info){footnote(numbering:"*",info)}],font:if en{latin-serif}else{zh-kai},size:13pt,pos:center,above:18pt,below:12pt,sticky:true)
  }
  if has(s("abstract")){
    row(if en{[Abstract]}else{[提　要]},font:if en{latin-serif}else{zh-kai},size:12pt,pos:center,above:12pt,below:10pt,sticky:true)
    row(s("abstract"),font:if en{latin-serif}else{zh-fangsong},size:if en{12pt}else{10.5pt},indent:if en{0pt}else{2em})
    if both-zh{row([另填的中文摘要仍保留於原稿，請合併至主摘要後提交。])}
  }
  if meta.keywords_list.len()>0{row([#if en{[Keywords: ]}else{[關鍵詞：]}#meta.keywords_list.join(if en{", "}else{"　"})],font:if en{latin-serif}else{zh-kai},size:9pt,below:12pt)}
  let fmt(..v)={
    let n=v.pos()
    let patterns=if en{("1.","1.1","1.1.1","a)") }else{("一、","（一）","1.","（1）","a)")}
    if en{numbering(patterns.at(calc.min(n.len() - 1,3)),..n)}else{numbering(patterns.at(calc.min(n.len() - 1,4)),n.last())}
  }
  set heading(numbering:fmt)
  show heading:set text(font:face,size:12pt,weight:"regular")
  show heading.where(level:1):set text(font:if en{latin-serif}else{zh-fangsong},size:17pt)
  show heading.where(level:1):set align(center)
  show heading.where(level:2):set text(font:if en{latin-serif}else{zh-sans},size:12pt)
  show heading.where(level:3):set text(font:if en{latin-serif}else{zh-kai},size:12pt)
  show heading:set par(first-line-indent:0pt,justify:false)
  show heading:set block(width:100%,above:12pt,below:8pt,sticky:true)
  show heading.where(level:1):set block(above:30pt,below:12pt)
  show quote.where(block:true):it=>block(width:100%,inset:(left:3em),above:4pt,below:4pt,{
    set text(font:if en{latin-serif}else{zh-kai},size:bsize)
    set par(first-line-indent:0pt,leading:lead,spacing:lead)
    it.body
  })
  if has(s("body")){
    if has(s("abstract")) or meta.keywords_list.len()>0{pagebreak(weak:true)}
    context{
      let headings=query(heading.where(level:1)).filter(h=>h.numbering!=none)
      if headings.len()>0{
        block(width:100%,above:10pt,below:10pt,inset:(left:45pt),{
          set par(first-line-indent:0pt,leading:9pt,spacing:9pt)
          for h in headings{block([#numbering(h.numbering,..counter(heading).at(h.location())) #h.body])}
        })
      }
    }
  }
  set figure(numbering:if en{"1"}else{"一"},gap:4pt)
  show figure:set block(above:5pt,below:5pt)
  show figure.where(kind:image):set figure(supplement:if en{[Figure]}else{[圖]})
  show figure.where(kind:table):set figure(supplement:if en{[Table]}else{[表]})
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.where(kind:table):set figure.caption(position:top)
  set figure.caption(separator:h(.5em))
  show figure.caption:c=>block(width:100%,sticky:c.position==top,{
    set text(font:if en{latin-serif}else{zh-kai},size:11pt)
    set par(first-line-indent:0pt,leading:5pt,spacing:5pt,justify:false)
    align(center,c)
    if c.position==top{v(4pt)}
  })
  set table(align:(x,y)=>if y==0{center+top}else{left+top})
  show table.cell:set text(size:9pt)
  show table.cell:set par(first-line-indent:0pt,leading:5pt,spacing:5pt,justify:false)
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
  for k in ("figures","tables","notes"){if has(s(k)){s(k)}}
  let entries=s("bib_entries")
  let bib=if entries==none{()}else{entries}
  let manual=s("bib_manual")
  let ordered(es)=es.sorted(key:e=>{
    let i=ord.position(x=>x==e.key)
    if i==none{(1,e.order)}else{(0,i)}
  })
  let historic=bib.filter(e=>e.key in primary)
  let near=bib.filter(e=>e.key not in primary)
  let east=near.filter(e=>e.lang in ("zh","ja","ko"))
  let west=near.filter(e=>e.lang not in ("zh","ja","ko"))
  let group(entries,title)=if entries.len()>0{
    row(title,font:if en{latin-serif}else{zh-kai},size:12pt,sticky:true)
    {set text(size:9pt);oni-bib-default(mode:"hanging",entries:ordered(entries),leading:5pt,entry-spacing:0pt,hanging-indent:10pt)}
  }
  if has(manual) or bib.len()>0{
    row(if en{[Bibliography]}else{[引用書目]},font:if en{latin-serif}else{zh-sans},size:12pt,above:15pt,sticky:true)
    if has(manual){row(manual,size:9pt)}
    if slots.bib_entries.any(e=>e.label!=none){
      {set text(size:9pt);oni-bib-default(mode:"hanging",entries:slots.bib_entries,leading:5pt,entry-spacing:0pt,hanging-indent:10pt)}
    }else{
      group(historic,if en{[I. Primary Sources]}else{[一、史料文獻]})
      if near.len()>0{
        row(if historic.len()>0{if en{[II. Secondary Studies]}else{[二、近人研究]}}else{if en{[I. Secondary Studies]}else{[一、近人研究]}},font:if en{latin-serif}else{zh-kai},size:12pt,sticky:true)
        group(east,if en{[East Asian Sources]}else{[中日韓文]})
        group(west,if en{[Western Sources]}else{[西文]})
      }
    }
  }
  let translated-title=if en{m("title_zh")}else{m("title_en")}
  let translated-abstract=if en{s("abstract-zh")}else{s("abstract-en")}
  let translated-keywords=if en{m("keywords_zh")}else{meta.keywords_en_list.join(", ")}
  if has(translated-title) or has(translated-abstract) or has(translated-keywords) or (not en and au.any(oni-a => oni-a.at("name_en", default: "") not in (none, ""))){
    pagebreak(weak:true)
    let trans-font=if en{zh-kai}else{latin-serif}
    row(if en{oni-passage("zh-TW",translated-title)}else{translated-title},font:trans-font,size:if en{21pt}else{16pt},pos:center,below:18pt,sticky:true)
    if (en and au.len()>0) or (not en and au.any(oni-a => oni-a.at("name_en", default: "") not in (none, ""))){
      let translated = if en {au.map(a=>a.name)} else {au.map(oni-a => oni-a.at("name_en", default: "")).filter(oni-name => oni-name not in (none, ""))}
      row(translated.join(if en{"　"}else{", "}),font:trans-font,size:13pt,pos:center,sticky:true)
    }
    if has(translated-abstract){
      row(if en{[提　要]}else{[Abstract]},font:trans-font,size:12pt,pos:center,sticky:true)
      row(if en{oni-passage("zh-TW",translated-abstract)}else{translated-abstract},font:if en{zh-fangsong}else{latin-serif},size:10.5pt)
    }
    if has(translated-keywords){row(if en{oni-passage("zh-TW",[關鍵詞：#translated-keywords])}else{[Keywords: #translated-keywords]},font:trans-font,size:9pt)}
  }
}
