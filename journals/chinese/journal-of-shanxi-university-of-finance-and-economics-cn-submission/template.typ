#import "/__oni__/prelude.typ": *

#let oni-template(meta:(:),slots:(:))={
  show: oni-academic-defaults
  show: oni-figures
  let field(k)=meta.at(k,default:"")
  let slot(k)=slots.at(k,default:none)
  let has(v)=v not in (none,"",[],[ ])
  let named=not meta.is_blind
  let authors=if named {meta.authors}else{()}
  let affiliations=authors.map(a=>a.affiliation_list).flatten()
  let units=affiliations.map(a=>a.name).filter(has).dedup()
  let names(en:false)=authors.filter(a=>not en or a.at("name_en",default:"") not in (none,"")).map(a=>if en and has(a.at("name_en",default:"")) {a.name_en}else{a.name}).join(if en {", "}else{"，"})
  let addresses(en:false)=units.map(u=>{
    let x=affiliations.find(a=>a.name==u and has(a.at("name_en",default:"")))
    if en and x!=none {x.name_en}else{u}
  }).join(if en {"; "}else{"；"})
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:25mm,numbering:"1",number-align:bottom+center)
  set text(font:zh-serif,size:10.5pt,lang:"zh",top-edge:10.5pt,bottom-edge:0pt)
  // Five-point Chinese font, exact 20 pt baselines, zero additional paragraph spacing.
  set par(first-line-indent:(amount:2em,all:true),leading:9.5pt,spacing:9.5pt,justify:true)
  let row(c,size:10.5pt,font:zh-serif,weight:"regular",pos:left,above:0pt,below:9.5pt,sticky:false)=block(width:100%,above:above,below:below,sticky:sticky,{
    set text(font:font,size:size,weight:weight,top-edge:size,bottom-edge:0pt)
    set par(first-line-indent:0pt,leading:20pt-size,spacing:20pt-size,justify:pos==left)
    align(pos,c)
  })
  let note-target(n)=label("sxufe-endnote-"+str(n))
  set footnote(numbering:"[1]")
  set footnote.entry(separator:[],clearance:0pt,gap:0pt)
  show footnote.entry: _=>[]
  show footnote:f=>context {
    let n=counter(footnote).at(f.location()).first()
    super(link(note-target(n),numbering("[1]",n)))
  }
  row(meta.title,font:zh-strong,size:18pt,weight:"bold",pos:center,below:10pt,sticky:true)
  if authors.len()>0 {row(names(),size:12pt,pos:center,sticky:true)}
  if units.len()>0 {row([（#addresses()）],pos:center)}
  if has(slot("abstract")) {row([#strong[摘要：]#slot("abstract")])}
  if meta.keywords_list.len()>0 {row([#strong[关键词：]#meta.keywords_list.join("；")])}
  let english=has(field("title_en")) or has(slot("abstract-en")) or meta.keywords_en_list.len()>0 or authors.any(oni-a => oni-a.at("name_en", default: "") not in (none, ""))
  if english {
    if has(field("title_en")) {row(field("title_en"),font:latin-serif,size:14pt,weight:"bold",pos:center,sticky:true)}
    if authors.any(oni-a => oni-a.at("name_en", default: "") not in (none, "")) {row(names(en:true),font:latin-serif,pos:center,sticky:true)}
    if units.len()>0 and (authors.any(a=>a.at("name_en",default:"") not in (none,"")) or authors.any(a=>a.at("affiliation_list",default:()).any(u=>u.at("name_en",default:"") not in (none,"")))) {row([(#addresses(en:true))],font:latin-serif,pos:center)}
    if has(slot("abstract-en")) {row([#strong[Abstract: ]#slot("abstract-en")],font:latin-serif)}
    if meta.keywords_en_list.len()>0 {row([#strong[Key words: ]#meta.keywords_en_list.join("; ")],font:latin-serif)}
  }
  if named {
    for (k,label) in (("funding","基金项目"),("author_bio","作者简介"),("corresponding_bio","通讯作者简介"),("contact_address","通信地址"),("contact_phone","联系电话"),("contact_email","电子邮箱")) {
      if has(field(k)) {row([#strong[#label：]#field(k)],size:10pt,below:5pt)}
    }
  }
  set heading(numbering:(..args)=>{
    let n=args.pos()
    if n.len()==1 {numbering("一、",n.last())}
    else if n.len()==2 {numbering("（一）",n.last())}
    else if n.len()==3 {numbering("1.",n.last())}
    else {numbering("（1）",n.last())}
  },supplement:[节])
  show heading:set block(above:9.5pt,below:9.5pt,sticky:true)
  show heading:set text(font:zh-strong,weight:"bold",size:10.5pt)
  show heading:set par(first-line-indent:0pt,justify:false,leading:9.5pt)
  show heading.where(level:1):set text(size:12pt)
  set figure(numbering:"1",gap:4pt)
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:image):set figure.caption(position:bottom)
  set figure.caption(separator:h(.5em))
  show figure.caption:set text(font:zh-serif,size:10.5pt)
  show figure.caption:set par(first-line-indent:0pt,leading:4pt,justify:false)
  show figure.caption:set align(center)
  show figure:set block(above:7pt,below:7pt)
  set table(align:left+top)
  show table.cell:set text(size:10.5pt)
  show table.cell:set par(first-line-indent:0pt,leading:4pt,spacing:4pt,justify:false)
  set math.equation(numbering:"(1)",supplement:[式])
  slot("body")
  if has(slot("appendix")) {{
      let ap-content=slot("appendix")
      let ap-items=ap-content.fields().at("children",default:(ap-content,))
      let ap-has-title=ap-items.any(x=>x.func()==heading and x.depth==1)
      counter(heading).update(0)
      let ap-heading(..ns)={
        let nums=ns.pos()
        if nums.len()==1 {[附录 #numbering("A",nums.first())]}
        else {numbering("A.1",..nums)}
      }
      set heading(numbering:ap-heading,supplement:[附录])
      let render-appendix(run,index)={
        counter(figure.where(kind:image)).update(0)
        counter(figure.where(kind:table)).update(0)
        counter(math.equation).update(0)
        let ap-number(n)=numbering("A1",index,n)
        show figure.where(kind:image):set figure(numbering:ap-number)
        show figure.where(kind:table):set figure(numbering:ap-number)
        set math.equation(numbering:n=>[(#ap-number(n))])
        run.join()
      }
      if not ap-has-title {
        heading(numbering:none)[附录 A]
        counter(heading).update(1)
        render-appendix(ap-items,1)
      }else{
        let ap-run=()
        let ap-index=1
        let ap-started=false
        for it in ap-items {
          if it.func()==heading and it.depth==1 {
            if ap-started {
              render-appendix(ap-run,ap-index)
              ap-run=()
              ap-index+=1
            }
            ap-started=true
          }
          ap-run.push(it)
        }
        render-appendix(ap-run,ap-index)
      }
    }}
  if named and has(slot("acknowledgements")) {row([致谢：#slot("acknowledgements")],above:8pt)}
  // Unified end-of-manuscript notes and references. Manually numbered text remains valid.
  context {
    let notes=query(footnote)
    let manual=slot("bib_manual")
    if notes.len()>0 or has(manual) {
      row([注释与参考文献],font:zh-strong,weight:"bold",above:9.5pt,sticky:true)
      for f in notes {
        let n=counter(footnote).at(f.location()).first()
        block(width:100%,below:4pt,{
          set par(first-line-indent:0pt,hanging-indent:2em,leading:5pt,spacing:5pt,justify:true)
          [#link(f.location(),numbering("[1]",n))#note-target(n) #f.body]
        })
      }
      if has(manual) {
        set par(first-line-indent:0pt,hanging-indent:2em,leading:5pt,spacing:5pt,justify:true)
        manual
      }
    }
  }
}
