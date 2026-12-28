#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:),slots: (:))={
  show: oni-academic-defaults
  let has(x)=x not in (none,"",[],[ ])
  let val(k)=meta.at(k,default:"")
  let part(k)=slots.at(k,default:none)
  let selected-file=meta.at("output_mode",default:"submission")
  let mode=if selected-file=="submission" {"manuscript"} else {selected-file}
  let hidden=meta.is_blind
  let persons=if hidden{()}else{meta.authors}
  let info=persons.map(a=>a.at("affiliation_list",default:())).flatten()
  let units=info.map(a=>a.name).filter(has).dedup()
  let named-notes=if hidden{()}else{(("funding","基金项目："),("author_bio","作者简介："),("corresponding_info","通信作者："),("contact_address","联系信息："),("reviewers","推荐审稿专家：")).filter(p=>has(val(p.first())))}
  set page(paper:"a4",margin:25.4mm,numbering:"1",number-align:bottom+center)
  set document(title:meta.title,author:persons.map(a=>a.name))
  set text(font:zh-serif,size:12pt,lang:"zh",top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:6pt,spacing:6pt,justify:true)
  let note-label(n)=label("csu-social-note-"+str(n))
  // Set the page-level rule before the first page content.
  set footnote(numbering:"①")
  set footnote.entry(separator:[],clearance:0pt,gap:0pt)
  show footnote.entry:e=>none
  show footnote.entry:set text(size:10.5pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:3pt,spacing:3pt)
  show footnote:f=>context{
    let n=counter(footnote).at(f.location()).first()
    super(link(note-label(n),numbering("①",n)))
  }
  let field(c,fs:12pt,face:zh-serif,weight:"regular",where:left,gap:6pt,sticky:false)=block(width:100%,below:gap,sticky:sticky,{
    set text(font:face,size:fs,weight:weight)
    set par(first-line-indent:0pt,leading:4pt,spacing:4pt,justify:where==left)
    align(where,c)
  })
  let authors(en:false)=persons.map(a=>{
    let s=a.at("name_en",default:"")
    if en and has(s){
      let p=s.split(" ").filter(has)
      if p.len()>1 and a.name.contains(regex("\\p{Han}")){[#upper(p.first()) #p.slice(1).join("-")]}else{s}
    }else{a.name}
    let ids=a.at("affiliation_list",default:()).map(u=>u.name).filter(x=>x in units).dedup()
    if units.len()>1 and ids.len()>0{super(ids.map(x=>str(units.position(u=>u==x)+1)).join(","))}
    if a.at("corresponding",default:false){super("*")}
  }).join(if en{", "}else{"，"})
  let organizations(en:false)={
    let result=()
    for (i,u) in units.enumerate(){
      let item=info.find(x=>x.name==u and has(x.at("name_en",default:"")))
      let v=if en{if item!=none{item.name_en}}else{u}
      if has(v){result.push(if units.len()>1{[#(i+1). #v]}else{v})}
    }
    result.join(if en{"; "}else{"；"})
  }
  let title-line()={
    field(meta.title,fs:20pt,face:zh-strong,weight:"bold",where:center,gap:12pt,sticky:true)
    if has(val("subtitle")){field([——#val("subtitle")],fs:15pt,where:center,sticky:true)}
  }
  let byline(en:false)={
    if persons.len()>0{
      field(authors(en:en),fs:12pt,face:if en{latin-serif}else{zh-serif},where:center,sticky:true)
      let us=organizations(en:en)
      if has(us){field([(#us)],fs:10.5pt,face:if en{latin-serif}else{zh-serif},where:center)}
    }
  }
  let author-cover()={
    title-line()
    if has(val("title_en")){field(val("title_en"),fs:14pt,face:latin-serif,weight:"bold",where:center,sticky:true)}
    byline()
    if has(val("title_en")){byline(en:true)}
    for (k,l) in named-notes{field([#strong[#l]#val(k)],fs:12pt)}
    if has(part("acknowledgements")){field([#strong[致谢：]#part("acknowledgements")])}
  }
  let cover-needed=not hidden and (persons.len()>0 or named-notes.len()>0 or has(part("acknowledgements")))
  if mode=="author-page"{
    if not hidden{author-cover()}else{title-line()}
  }else{
    if mode=="submission" and cover-needed{
      author-cover()
      pagebreak()
    }
    title-line()
    if not hidden{byline()}
    if has(part("abstract")){field([#strong[摘要：]#part("abstract")],fs:10.5pt,sticky:meta.keywords_list.len()>0)}
    if meta.keywords_list.len()>0{field([#strong[关键词：]#meta.keywords_list.join("；")],fs:10.5pt)}
    if has(val("clc")) or has(val("document_code")){
      field({
        if has(val("clc")){[中图分类号：#val("clc")]}
        if has(val("document_code")){h(2em);[文献标识码：#val("document_code")]}
      },fs:10.5pt)
    }
    if named-notes.len()>0{
      for (k,l) in named-notes{field([#strong[#l]#val(k)],fs:10.5pt)}
    }
    set heading(numbering:(..ns)=>{
      let n=ns.pos()
      if n.len()==1{numbering("一、",n.last())}
      else if n.len()==2{[（#numbering("一",n.last())）]}
      else if n.len()==3{numbering("1.",n.last())}
      else{[（#numbering("1",n.last())）]}
    })
    show heading:set text(font:zh-strong,size:12pt,weight:"bold")
    show heading.where(level:1):set text(size:14pt)
    show heading.where(level:2):set text(font:zh-serif)
    show heading.where(level:3):set text(font:zh-serif,weight:"regular")
    show heading:set par(first-line-indent:0pt,leading:6pt,spacing:6pt,justify:false)
    show heading:set block(above:8pt,below:6pt,sticky:true)
    show heading:set align(left)
    show ref:it=>if it.element!=none and it.element.func()==heading and it.element.numbering==none{link(it.target,it.element.body)}else{it}
    set figure(numbering:"1")
    show figure:set block(above:6pt,below:6pt)
    show figure.where(kind:image):set figure(supplement:[图])
    show figure.where(kind:table):set figure(supplement:[表],gap:4pt)
    set figure.caption(separator:h(.5em))
    show figure.caption:set text(font:zh-serif,size:10.5pt)
    show figure.caption:set par(first-line-indent:0pt,leading:3pt,spacing:3pt,justify:false)
    show table.cell:set text(size:10.5pt)
    show table.cell:set par(first-line-indent:0pt,leading:3pt,spacing:3pt,justify:false)
    show: oni-figures.with(layout:p=>{
      p.words
      if p.kind==table{
        block(width:100%,sticky:true,below:7pt,align(center,p.captions))
        align(center,p.body)
      }else{
        align(center,p.body)
        align(center,p.captions)
      }
      if p.note!=none{block(width:100%,above:3pt,align(left,text(size:9pt,p.note)))}
    })
    set math.equation(numbering:"(1)",number-align:end)
    if has(part("body")){part("body")}
    if has(part("appendix")){
      let app-label = [附录]
      let app = part("appendix")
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
    }
    if not hidden and has(part("acknowledgements")){heading(numbering:none)[致谢];part("acknowledgements")}
    context{
      let entries=query(footnote)
      if entries.len()>0{
        field([注释：],face:zh-strong,weight:"bold",sticky:true)
        for f in entries{
          let n=counter(footnote).at(f.location()).first()
          field([#numbering("①",n)#note-label(n) #f.body],fs:10.5pt,gap:3pt)
        }
      }
    }
    if has(part("bibliography")){
      heading(numbering:none)[参考文献]
      render-bib(part("bibliography"),size:10.5pt,leading:4pt,entry-spacing:4pt)
    }
    if has(val("title_en")) or has(part("abstract-en")) or meta.keywords_en_list.len()>0{
      if has(val("title_en")){field(val("title_en"),fs:14pt,face:latin-serif,weight:"bold",where:center,sticky:true)}
      if not hidden{byline(en:true)}
      if has(part("abstract-en")){field([#strong[Abstract: ]#part("abstract-en")],fs:10.5pt,face:latin-serif,sticky:meta.keywords_en_list.len()>0)}
      if meta.keywords_en_list.len()>0{field([#strong[Key words: ]#meta.keywords_en_list.join("; ")],fs:10.5pt,face:latin-serif)}
    }
  }
}
