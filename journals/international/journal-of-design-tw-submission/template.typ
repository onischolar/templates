#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": oni-bib-default

#let oni-template(meta: (:),slots: (:))={
  let render-appendix(doc, appendix-label: "附錄") = {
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
  }
  let en=meta.lang_code=="en"
  show: oni-academic-defaults.with(continued:(i,last)=>if i>0{block({if en{[(Continued)]}else{[（續）]};v(4pt)})},repeat-caption:true,table-align:left)
  show: oni-figures
  let m(k)=meta.at(k,default:"")
  let both-zh=meta.lang_code!="en" and slots.at("abstract",default:none) not in (none,[],[ ],"") and slots.at("abstract-zh",default:none) not in (none,[],[ ],"")
  let s(k)=if k=="abstract" and meta.lang_code!="en" and slots.at(k,default:none) in (none,[],[ ],""){slots.at("abstract-zh",default:none)}else{slots.at(k,default:none)}
  let has(c)=c not in (none,"",[])
  let signed=m("document_kind")=="accepted" and not meta.is_blind
  let authors=if signed {meta.authors}else{()}
  let face=if en{latin-serif}else{zh-serif}
  let wanted=if has(m("order_keys")){str(m("order_keys")).split().filter(has)}else{()}
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:(top:84.95pt,right:73.7pt,bottom:62.35pt,left:70.9pt),header:context{
    set text(font:face,size:8pt)
    set par(first-line-indent:0pt)
    align(right,counter(page).display("1"))
    line(length:100%,stroke:.5pt)
  })
  set text(font:face,size:10pt,lang:if en{"en"}else{"zh"},region:if en{none}else{"TW"},top-edge:10pt,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:7pt,spacing:13pt,justify:true)
  let note-label(n)=label("jod-endnote-"+str(n))
  set footnote(numbering:"1")
  set footnote.entry(separator:[],clearance:0pt,gap:0pt)
  show footnote.entry:_=>[]
  show footnote:f=>context{
    let n=counter(footnote).at(f.location()).first()
    super(link(note-label(n),str(n)))
  }
  let row(c,face:face,size:10pt,weight:"regular",pos:left,above:6pt,below:6pt,sticky:false,indent:0pt)=if has(c){
    block(width:100%,above:above,below:below,sticky:sticky,{
      set text(font:face,size:size,weight:weight,top-edge:size,bottom-edge:0pt)
      set par(first-line-indent:(amount:indent,all:true),leading:calc.max(3pt,17pt - size),spacing:7pt,justify:pos==left)
      align(pos,c)
    })
  }
  row(meta.title,face:if en{latin-sans}else{zh-kai},size:20pt,weight:"bold",pos:center,above:30pt,below:24pt,sticky:true)
  if signed and authors.len()>0{
    row(authors.map(a=>a.name).join("　"),face:if en{latin-sans}else{zh-kai},size:15pt,pos:center,sticky:true)
    for a in authors{
      let units=a.at("affiliation_list",default:()).map(u=>if en{u.at("name_en",default:u.name)}else{u.name}).filter(has)
      if units.len()>0{row(units.join("；"),size:11pt,pos:center,above:2pt,below:2pt)}
      if has(a.at("email",default:"")){row(a.email,face:latin-serif,size:10pt,pos:center,above:2pt,below:2pt)}
    }
    if has(m("author_bio")){row(m("author_bio"),size:10pt,pos:center)}
  }
  let first-abstract=if en and has(s("abstract-en")){s("abstract-en")}else{s("abstract")}
  let first-keys=if en and meta.keywords_en_list.len()>0{meta.keywords_en_list}else{meta.keywords_list}
  if has(first-abstract){
    row(if en{[Abstract]}else{[摘　要]},face:if en{latin-serif}else{zh-strong},size:16pt,weight:"bold",pos:center,above:18pt,below:14pt,sticky:true)
    row(first-abstract,size:if en{10.5pt}else{9pt},indent:2em)
    if both-zh{row([另填的中文摘要仍保留於原稿，請合併至主摘要後提交。],size:9pt)}
  }
  if first-keys.len()>0{row([#strong(if en{[Keywords: ]}else{[關鍵詞：]})#first-keys.join(if en{", "}else{"、"})],size:9pt,above:12pt,below:18pt)}
  set heading(numbering:(..v)=>{
    let n=v.pos()
    if n.len()==1{numbering(if en{"1."}else{"一、"},n.first())}
    else if n.len()==2{str(n.first())+"-"+str(n.last())}
    else if n.len()==3{str(n.first())+"-"+str(n.at(1))+"."+str(n.last())}
    else if n.len()==4{str(n.last())}
    else{numbering("（1）",n.last())}
  })
  show heading:set text(font:if en{latin-sans}else{zh-strong},size:10pt,weight:"bold")
  show heading.where(level:1):set text(font:if en{latin-sans}else{zh-kai},size:17pt)
  show heading.where(level:1):set align(center)
  show heading:set par(first-line-indent:0pt,justify:false)
  show heading:set block(width:100%,above:12pt,below:12pt,sticky:true)
  set figure(numbering:"1",gap:4pt)
  show figure:set block(above:6pt,below:6pt)
  show figure.where(kind:image):set figure(supplement:if en{[Fig.]}else{[圖]})
  show figure.where(kind:table):set figure(supplement:if en{[Table]}else{[表]})
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.where(kind:table):set figure.caption(position:top)
  set figure.caption(separator:[. ])
  show figure.caption:c=>block(width:100%,sticky:c.position==top,{
    set text(font:if en{latin-sans}else{zh-strong},size:9pt,weight:"bold")
    set par(first-line-indent:0pt,leading:5pt,spacing:5pt,justify:false)
    align(if c.position==top{left}else{center},c)
    if c.position==top{v(4pt)}
  })
  set table(align:(x,y)=>if y==0{center+top}else{left+top},fill:(x,y)=>if calc.even(y){luma(235)}else{none})
  show table.cell:set text(size:9pt)
  show table.cell:set par(first-line-indent:0pt,leading:5pt,spacing:5pt,justify:false)
  set math.equation(numbering:"(1)",supplement:if en{[Eq.]}else{[式]})
  s("body")
  if signed and (has(m("funding")) or has(s("acknowledgements")) or has(m("contact"))){
    row(if en{[Acknowledgements]}else{[誌謝]},weight:"bold",size:12pt,sticky:true)
    if has(m("funding")){row(m("funding"))}
    if has(s("acknowledgements")){s("acknowledgements")}
    if has(m("contact")){row(m("contact"))}
  }
  context{
    let notes=query(footnote)
    if notes.len()>0 or has(s("notes")){
      row(if en{[Notes]}else{[註釋]},weight:"bold",size:12pt,sticky:true)
      set text(size:9pt)
      set par(first-line-indent:0pt,hanging-indent:1.5em,leading:8pt,spacing:8pt)
      for f in notes{
        let n=counter(footnote).at(f.location()).first()
        [#str(n).#note-label(n) #f.body]
        parbreak()
      }
      if has(s("notes")){s("notes")}
    }
  }
  let entries=slots.at("bib_entries",default:())
  let manual=s("bib_manual")
  if has(manual) or entries.len()>0{
    row(if en{[References]}else{[參考文獻]},weight:"bold",size:12pt,sticky:true)
    if has(manual){manual}
    let order(e)={
      let a=wanted.position(k=>k==e.key or k==e.id)
      if a==none{wanted.len()+e.order}else{a}
    }
    let west=entries.filter(e=>e.lang not in ("zh","ja")).sorted(key:order)
    let east=entries.filter(e=>e.lang in ("zh","ja")).sorted(key:order)
    let ordered=west+east
    let numbered=if entries.any(e=>e.label!=none){entries}else{ordered.enumerate().map(((i,e))=>{let v=e;v.insert("label",[ #str(i+1).]);v})}
    oni-bib-default(mode:"hanging",entries:numbered,hanging-indent:2em,leading:7pt,entry-spacing:7pt)
  }
  if has(s("appendix")){render-appendix(s("appendix"), appendix-label: if en{"Appendix"}else{"附錄"})}
  if not en and (has(m("title_en")) or has(s("abstract-en")) or meta.keywords_en_list.len()>0){
    pagebreak(weak:true)
    if has(m("title_en")){row(m("title_en"),face:latin-sans,size:20pt,weight:"bold",pos:center,sticky:true)}
    if signed{
      let names=authors.map(a=>a.at("name_en",default:"")).filter(has)
      let units=authors.map(a=>a.at("affiliation_list",default:()).map(u=>u.at("name_en",default:"")).filter(has)).flatten().dedup()
      if names.len()>0{row(names.join(", "),face:latin-sans,size:15pt,pos:center,sticky:true)}
      if units.len()>0{row(units.join("; "),face:latin-serif,size:11pt,pos:center)}
    }
    if has(s("abstract-en")){row([Abstract],face:latin-serif,size:16pt,weight:"bold",pos:center,sticky:true);row(s("abstract-en"),face:latin-serif,size:10.5pt,indent:2em)}
    if meta.keywords_en_list.len()>0{row([#strong[Keywords: ]#meta.keywords_en_list.join(", ")],face:latin-serif,above:12pt)}
  }
  if en and (has(m("title_zh")) or has(s("abstract-zh")) or has(m("keywords_zh"))){
    pagebreak(weak:true)
    if has(m("title_zh")){row(oni-passage("zh-TW",m("title_zh"),kind:"sans"),size:20pt,weight:"bold",pos:center,sticky:true)}
    if has(s("abstract-zh")){row(oni-passage("zh-TW",[摘　要],kind:"sans"),size:16pt,weight:"bold",pos:center,sticky:true);row(oni-passage("zh-TW",s("abstract-zh")),size:9pt,indent:2em)}
    if has(m("keywords_zh")){row(oni-passage("zh-TW",[#strong[關鍵詞：]#m("keywords_zh")]),above:12pt)}
  }
}
