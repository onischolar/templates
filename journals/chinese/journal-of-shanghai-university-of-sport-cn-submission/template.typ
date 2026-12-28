#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  let render-appendix(doc) = {
    if doc in (none, [], [ ]) { return }
    counter(heading).update(0)
    set heading(numbering: (..args) => {
      let ns = args.pos()
      if ns.len() == 1 { "附录 " + numbering("A", ns.first()) }
      else { numbering("A.1", ..ns) }
    }, supplement: [附录])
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
  show:oni-academic-defaults
  set footnote(numbering: page-footnotes("①"))
  show: oni-caption-en-above
  let g(k)=meta.at(k,default:"")
  let s(k)=slots.at(k,default:[])
  let has(k)=s(k) not in (none,[])
  let authors=if meta.is_blind{()}else{meta.authors}
  let records=authors.map(a=>a.affiliation_list).flatten()
  let units=records.map(u=>u.name).dedup()
  let names(en:false)=authors.filter(a=>not en or a.at("name_en",default:"") not in (none,"")).map(a=>{
    let name=if en{a.name_en}else{a.name}
    let listed=a.affiliation_list.filter(u=>not en or records.any(r=>r.name==u.name and r.at("name_en",default:"") not in (none,"")))
    let ix=listed.map(u=>str(units.position(n=>n==u.name)+1)).dedup()
    [#name#if ix.len()>0{super(ix.join(","))}]
  }).join(if en{[, ]}else{[，]})
  let unit-line(en:false)=units.enumerate().map(((i,u))=>{
    let ue=records.find(x=>x.name==u and x.at("name_en",default:"") not in (none,""))
    let name=if en{if ue==none{""}else{ue.name_en}}else{u}
    if name!=""{[#(i+1). #name]}
  }).filter(x=>x!=none).join(if en{[; ]}else{[；]})
  let size=10.3pt
  let pitch=16.6pt
  let lead=pitch - size
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(width:216mm,height:303mm,margin:(inside:65pt,outside:48pt,top:100pt,bottom:64pt),binding:left,columns:2,numbering:"1")
  set columns(gutter:21pt)
  set text(font:zh-serif,size:size,lang:"zh",top-edge:size,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:lead,spacing:lead,justify:true)
  set heading(numbering:"1.1")
  show heading:hd=>context{
    let n=if hd.numbering==none{[]}else{numbering(hd.numbering,..counter(heading).at(hd.location()))}
    block(width:100%,sticky:true,above:if hd.level==1{pitch}else{lead},below:lead,{
      set par(first-line-indent:0pt,leading:lead,spacing:lead,justify:false)
      text(font:zh-sans,weight:"bold",size:if hd.level==1{11.8pt}else{size},[#n#h(.85em)#hd.body])
    })
  }
  let foot=counter(footnote)
  set footnote.entry(separator:line(length:30%,stroke:.4pt),gap:4pt,clearance:10pt)
  show footnote.entry:set text(font:zh-serif,size:9pt,top-edge:9pt,bottom-edge:0pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:5pt,spacing:5pt)
  let full(c,font:zh-serif,size:size,weight:"regular",gap:lead)=block(width:100%,sticky:true,above:gap,below:gap,align(left,{
    set text(font:font,size:size,weight:weight,top-edge:size,bottom-edge:0pt)
    set par(first-line-indent:0pt,leading:calc.max(4pt,pitch - size),spacing:lead,justify:false)
    c
  }))
  let field(label,value)=if value not in ("",none,[]){
    block(width:100%,above:lead,below:lead,{
      set par(first-line-indent:0pt,leading:lead,spacing:lead)
      [#strong(label)#value]
    })
  }
  let front={
    full(meta.title,font:zh-sans,size:20.6pt,weight:"bold",gap:lead)
    if authors.len()>0{
      full(names(),font:zh-kai,size:11.8pt)
      if units.len()>0 and unit-line() not in (none,"",[]){full([（#unit-line()）],size:7.8pt)}
    }
    if has("abstract") or meta.keywords_list.len()>0 or g("classification")!="" or g("document_code")!=""{
      block(width:100%,above:pitch,below:pitch,{
        set text(font:zh-kai,size:9.8pt,top-edge:9.8pt,bottom-edge:0pt)
        set par(first-line-indent:0pt,leading:5.5pt,spacing:5.5pt)
        if has("abstract"){
          grid(columns:(auto,1fr),gutter:5pt,
            text(font:zh-sans,weight:"bold")[摘　要：],s("abstract"))
        }
        field([关键词：],meta.keywords_list.join("；"))
        if g("classification")!="" or g("document_code")!=""{
          set text(font:zh-serif)
          if g("classification")!=""{[#text(font:zh-sans,weight:"bold")[中图分类号：]#g("classification")]}
          if g("classification")!="" and g("document_code")!=""{h(1.4em)}
          if g("document_code")!=""{[#text(font:zh-sans,weight:"bold")[文献标志码：]#g("document_code")]}
        }
      })
    }
    if g("academic_highlights")!=""{field([论文学术亮点说明：],g("academic_highlights"))}
  }
  place(top,scope:"parent",float:true,clearance:pitch,front)
  if not meta.is_blind{
    let contacts=authors.filter(a=>a.at("email",default:"") not in (none,"")).map(a=>[#a.name：#a.email])
    let notes=(
      if g("funding")!=""{[#strong[基金项目：]#g("funding")]},
      if g("author_bio")!=""{[#strong[第一作者简介：]#g("author_bio")]},
      if g("corresponding_author")!=""{[#strong[通信作者：]#g("corresponding_author")]},
      if contacts.len()>0{[#strong[电子邮箱：]#contacts.join("；")]},
    ).filter(x=>x!=none)
    if notes.len()>0{
      footnote(numbering:n=>[],notes.join(linebreak()))
      counter(footnote).update(0)
    }
  }
  set figure(numbering:"1",gap:5pt)
  set figure.caption(separator:h(.8em))
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure:set block(above:pitch,below:pitch)
  show figure:f=>{
    show block.where(above:.35em):set block(width:100%)
    f
  }
  show figure.caption:set text(size:8.8pt,weight:"bold")
  show figure.caption:set par(first-line-indent:0pt,leading:5pt,spacing:5pt)
  show table.cell:set text(size:8.8pt)
  show table.cell:set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
  set math.equation(numbering:"(1)",number-align:right,supplement:[式])
  s("body")
  if has("appendix"){render-appendix(s("appendix"))}
  if not meta.is_blind and g("author_contributions")!=""{
    field([作者贡献声明：],g("author_contributions"))
  }
  if not meta.is_blind and has("acknowledgements"){field([致谢：],s("acknowledgements"))}
  if has("bibliography"){
    block(width:100%,sticky:true,above:pitch,below:lead,text(font:zh-sans,size:10.3pt,weight:"bold")[参考文献])
    render-bib(s("bibliography"),size:8.8pt,leading:6.8pt,hanging-indent:2em)
  }
  if g("title_en")!="" or has("abstract-en") or meta.keywords_en_list.len()>0{
    let tail={
      set text(font:latin-serif,size:10.8pt,top-edge:10.8pt,bottom-edge:0pt)
      if g("title_en")!=""{full(g("title_en"),font:latin-serif,size:13.7pt,weight:"bold",gap:lead)}
      if authors.len()>0{
        let native=names(en:true)
        let eng-names=if native not in (none,"",[]){native}else{g("author_names_en")}
        if eng-names not in ("",none,[]){full(emph(eng-names),font:latin-serif,size:11.8pt)}
      }
      if has("abstract-en"){field([Abstract: ],s("abstract-en"))}
      if meta.keywords_en_list.len()>0{field([Keywords: ],meta.keywords_en_list.join("; "))}
      if authors.len()>0{
        let eng-units=unit-line(en:true)
        if eng-units not in (none,"",[]){field([Authors' addresses: ],eng-units)}
      }
    }
    set page(columns:1)
    tail
  }
}
