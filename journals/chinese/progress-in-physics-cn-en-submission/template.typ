#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  // Notes in the front matter remain readable without relying on page-bottom
  // placement inside a floating full-width block.
  let abstract-note(c, en:false) = {
    show footnote: note => if en {[(#note.body)]} else {[（#note.body）]}
    c
  }
  let contains-note(c) = if c in (none,[],[ ],"") {false}
    else if c.func() == footnote {true}
    else if c.has("children") {c.children.any(contains-note)}
    else if c.has("body") {contains-note(c.body)}
    else {false}
  let slots = slots
  for k in ("abstract","abstract-en") {
    let c = slots.at(k,default:none)
    if contains-note(c){slots.insert(k,abstract-note(c,en:k=="abstract-en"))}
  }

  show:oni-academic-defaults
  let en=meta.lang_code=="en"
  let review=en and meta.at("submission_layout",default:"formatted")=="review"
  let s(k)=slots.at(k,default:none)
  let p(k)=meta.at(k,default:"")
  let has(v)=v not in (none,[],[ ],"",())
  let authors=if meta.is_blind{()}else{meta.authors}
  let people=authors.map(a=>a.name)
  let aff=authors.map(a=>a.affiliation_list).flatten()
  let units=aff.map(u=>u.name).filter(has).dedup()
  let number(u)=str(units.position(v=>v==u)+1)
  let english(u)=aff.find(a=>a.name==u and has(a.at("name_en",default:none)))
  let names(trans:false)=authors.map(a=>{
    let name=a.at(if trans{"name_en"}else{"name"},default:"")
    let ids=a.affiliation_list.map(u=>u.name).filter(u=>u in units and (not trans or english(u)!=none)).map(number).dedup()
    let mark=if a.at("corresponding",default:false){"*"}else{""}
    if has(name){[#name#if ids.len()>0 or mark!=""{super(ids.join(",")+mark)}]}
  }).filter(has).join(", ")
  let addresses(trans:false)=units.filter(u=>not trans or english(u)!=none).map(u=>[#number(u). #if trans{english(u).name_en}else{u}])
  let mails=authors.filter(a=>a.at("corresponding",default:false)).map(a=>a.at("email",default:"")).filter(has).dedup()
  let bsize=if review{12pt}else{10pt}
  let lead=if review{12pt}else{3.2pt}
  let bf=if en{latin-serif}else{zh-serif}
  set document(title:meta.title,author:people)
  set page(width:595.28pt,height:if review{841.89pt}else{807.87pt},margin:if review{32mm}else{(left:52.1pt,right:52.1pt,top:70pt,bottom:59pt)},columns:if review{1}else{2},numbering:"1",number-align:center)
  set columns(gutter:9pt)
  set text(font:bf,size:bsize,lang:meta.lang_code,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:if en{1em}else{2em},all:true),leading:lead,spacing:lead,justify:not review)
  let row(c,size:bsize,font:bf,bold:false,a:left,space:lead,sticky:false)=if has(c){
    block(width:100%,above:space,below:space,sticky:sticky,{
      set text(font:font,size:size,weight:if bold{"bold"}else{"regular"})
      set par(first-line-indent:0pt,leading:calc.max(lead,2pt),spacing:lead,justify:a==left and not review)
      align(a,c)
    })
  }
  let front={
    row(meta.title,size:if review{18pt}else{14.35pt},font:if en{latin-sans}else{zh-strong},bold:true,space:10pt,sticky:true)
    if authors.len()>0{
      row(names(),size:10pt,space:3pt,sticky:true)
      for unit in addresses(){row(unit,size:8pt,space:1pt)}
    }
    if has(s("abstract")){row([#strong[#if en{[Abstract: ]}else{[摘要：]}]#s("abstract")],size:bsize,space:7pt)}
    if meta.keywords_list.len()>0{row([#strong[#if en{[Key words: ]}else{[关键词：]}]#meta.keywords_list.join(if en{"; "}else{"；"})],size:bsize,space:5pt)}
    let fields=(if has(p("clc")){[#if en{[CLC number: ]}else{[中图分类号：]}#p("clc")]},if has(p("document_code")){[#if en{[Document code: ]}else{[文献标识码：]}#p("document_code")]},if has(p("pacs")){[PACS: #p("pacs")]}).filter(has)
    if fields.len()>0{row(fields.join(h(1.5em)),size:9pt,space:5pt)}
  }
  if review{
    front
  }else if has(s("body")){
    place(top,scope:"parent",float:true,block(width:100%,front))
  }else{
    set page(columns:1)
    front
  }
  show footnote.entry:set text(size:8pt,font:bf)
  show footnote.entry:set par(first-line-indent:0pt,leading:3.5pt,spacing:3.5pt)
  if not meta.is_blind and ((p("funding"),p("correspondence"),p("contact"),p("received")).any(has) or mails.len()>0){
    footnote(numbering:_=>[],{
      set par(first-line-indent:0pt)
      if has(p("received")){[#if en{[Received date: ]}else{[收稿日期：]}#p("received")];parbreak()}
      if has(p("funding")){[#if en{[Funding: ]}else{[基金项目：]}#p("funding")];parbreak()}
      if has(p("correspondence")) or has(p("contact")) or mails.len()>0{
        [\* #if en{[Corresponding author: ]}else{[通信作者：]}#p("correspondence")#if has(p("contact")){h(.5em);p("contact")}#if mails.len()>0{h(.5em);[E-mail: #mails.join("; ")]}]
      }
    })
    counter(footnote).update(0)
  }
  let hnum(..ns)={
    let nums=ns.pos()
    let n=nums.last()
    if nums.len()==1{numbering("I.",n)}
    else if nums.len()==2{numbering("A.",n)}
    else if nums.len()==3{numbering("1.",n)}
    else{numbering("(1)",n)}
  }
  set heading(numbering:hnum)
  show heading:set par(first-line-indent:0pt,leading:lead,spacing:lead,justify:false)
  show heading:set text(font:if en{latin-sans}else{zh-strong},weight:"bold")
  show heading.where(level:1):set text(size:if review{14pt}else{10pt})
  show heading.where(level:2):set text(size:bsize)
  show heading.where(level:3):set text(size:bsize)
  show heading:it=>block(width:100%,above:lead+4pt,below:lead+2pt,sticky:true,[#if it.numbering!=none{counter(heading).display(it.numbering);h(.5em)}#it.body])
  if not review and meta.at("show_contents",default:"yes")=="yes"{
    context{
      let hs=query(heading).filter(h=>h.outlined and h.level<=3)
      if hs.len()>0{
        row(if en{[CONTENTS]}else{[目 录]},size:10pt,font:bf,space:6pt,sticky:true)
        for item in hs{
          let loc=item.location()
          let mark=if item.numbering!=none{numbering(item.numbering,..counter(heading).at(loc))}else{[]}
          block(width:100%,inset:(left:(item.level - 1)*1em),above:2pt,below:2pt,{
            set text(font:bf,size:8pt)
            set par(first-line-indent:0pt,justify:false)
            link(loc,[#mark #item.body #h(1fr) #loc.page()])
          })
        }
      }
    }
  }
  show:oni-figures.with(translated:if en{(:)}else{(image:[Fig.],table:[Table])})
  set figure(numbering:"1",gap:4pt)
  show figure.where(kind:image):set figure(supplement:if en{[Fig.]}else{[图]})
  show figure.where(kind:table):set figure(supplement:if en{[Table]}else{[表]})
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure:set block(above:5pt,below:5pt)
  show figure.caption:set text(size:8.5pt,font:bf)
  show figure.caption:set par(first-line-indent:0pt,leading:3pt,spacing:3pt,justify:false)
  set figure.caption(separator:[. ])
  set table(align:left+top,inset:(x:3pt,y:2.5pt))
  show table.cell:set text(size:9pt,font:bf)
  show table.cell:set par(first-line-indent:0pt,leading:4pt,spacing:4pt,justify:false)
  set math.equation(numbering:"(1)",number-align:right,supplement:if en{[Eq.]}else{[式]})
  if review{
    // The numbered image is still visible and referenceable in the review file.
    // Legends are collected separately from public figure parts for the old hard-copy instructions.
    show figure.where(kind:image):f=>context{
      let parts=oni-parts(f)
      if parts==none{return f}
      let n=f.counter.get().first()
      [#metadata((n:n,title:parts.title,translated:parts.translated,note:parts.note)) <pip-legend>]
      row([Fig. #n.],a:center,sticky:true)
      align(center,parts.body)
      parts.footnotes
    }
    show figure.where(kind:table):f=>context{
      let parts=oni-parts(f)
      if parts==none{return f}
      let n=f.counter.get().first()
      [#metadata((n:n,body:parts.body,title:parts.title,note:parts.note,translated:parts.translated,footnotes:parts.footnotes)) <pip-table>]
      row(link(label("pip-table-"+str(n)),[Table #n about here.]),a:center)
    }
    if has(s("body")){s("body")}
    if not meta.is_blind and has(s("acknowledgements")){heading(numbering:none)[ACKNOWLEDGEMENTS];s("acknowledgements")}
    if has(s("appendix")){s("appendix")}
  }else{
    if has(s("body")){s("body")}
    if not meta.is_blind and has(s("acknowledgements")){heading(numbering:none)[#if en{[ACKNOWLEDGEMENTS]}else{[致 谢]}];s("acknowledgements")}
    if has(s("appendix")){s("appendix")}
  }
  if has(s("bibliography")) or has(s("bib_manual")){
    heading(numbering:none)[#if en{[REFERENCES]}else{[参考文献]}]
    if has(s("bibliography")){render-bib(s("bibliography"),size:if review{11pt}else{8pt},leading:if review{9pt}else{2.5pt},hanging-indent:1em)}
    else{render-bib(s("bib_manual"),size:if review{11pt}else{8pt},leading:if review{9pt}else{2.5pt},hanging-indent:1em)}
  }
  if review{
    context{
      let legends=query(<pip-legend>)
      if legends.len()>0{
        row([Figure captions],font:latin-sans,bold:true,sticky:true)
        for e in legends{
          row([#link(e.location(),[Fig. #e.value.n.]) #e.value.title])
          if e.value.translated!=none{row(e.value.translated)}
          if e.value.note!=none{row(e.value.note)}
        }
      }
      let tables=query(<pip-table>)
      if tables.len()>0{
        row([Tables],font:latin-sans,bold:true,sticky:true)
        for e in tables{
          [#row([Table #e.value.n. #e.value.title],a:center,sticky:true)#label("pip-table-"+str(e.value.n))]
          if e.value.translated!=none{row(e.value.translated,a:center,sticky:true)}
          e.value.body
          if e.value.note!=none{row(e.value.note)}
          e.value.footnotes
        }
      }
    }
  }
  let second=if en{(p("title_zh"),p("abstract_zh"),p("keywords_zh")).any(has)}else{has(p("title_en")) or has(s("abstract-en")) or meta.keywords_en_list.len()>0}
  if second{
    if not review{set page(columns:1)}
    if en{
      row(p("title_zh"),size:14.35pt,font:zh-serif,a:center,bold:true,sticky:true)
      if not meta.is_blind{
        row(p("authors_zh"),size:10pt,font:zh-serif,a:center,sticky:true)
        row(p("affiliations_zh"),size:8pt,font:zh-serif,a:center)
      }
      if has(p("abstract_zh")){row([#strong[摘要：]#p("abstract_zh")],font:zh-serif)}
      if has(p("keywords_zh")){row([#strong[关键词：]#p("keywords_zh")],font:zh-serif)}
    }else{
      row(p("title_en"),size:14.35pt,font:latin-serif,a:center,bold:true,sticky:true)
      row(names(trans:true),size:10pt,font:latin-sans,a:center,sticky:true)
      for unit in addresses(trans:true){row(unit,size:8pt,font:latin-serif,a:center,space:1pt)}
      if has(s("abstract-en")){row([#strong[Abstract: ]#s("abstract-en")],font:latin-serif)}
      if meta.keywords_en_list.len()>0{row([#strong[Key words: ]#meta.keywords_en_list.join("; ")],font:latin-serif)}
    }
  }
}
