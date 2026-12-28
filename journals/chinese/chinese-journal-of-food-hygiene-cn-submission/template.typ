#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta:(:),slots:(:))={
  show: oni-academic-defaults
  show: oni-figures.with(translated:(image:[Figure],table:[Table]),layout:p=>{
    if p.kind==image and not p.above {
      p.body
      if p.note!=none {block(above:3pt,align(center,text(size:9pt,p.note)))}
      p.captions
    }else{
      if p.above {
        p.words
        p.captions
      }
      p.body
      if not p.above {p.captions}
      if p.note!=none {block(above:3pt,align(left,text(size:9pt,p.note)))}
    }
    p.footnotes
  })
  let field(k)=meta.at(k,default:"")
  let slot(k)=slots.at(k,default:none)
  let has(x)=x not in (none,"",[],[ ])
  let named=not meta.is_blind
  let authors=if named {meta.authors}else{()}
  let affiliations=authors.map(a=>a.affiliation_list).flatten()
  let units=affiliations.map(u=>u.name).filter(has).dedup()
  let authors-text(en:false)=authors.filter(a => not en or a.at("name_en", default: "") not in (none, "")).map(a=>{
    let ids=a.affiliation_list.map(u=>u.name).filter(u=>u in units).dedup().map(u=>str(units.position(n=>n==u)+1))
    [#if en and has(a.at("name_en",default:"")) {a.name_en}else{a.name}#if units.len()>1 and ids.len()>0 {super(ids.join(","))}]
  }).join(if en {", "}else{"，"})
  let units-text(en:false)=units.enumerate().map(((i,u))=>{
    let e=affiliations.find(x=>x.name==u and has(x.at("name_en",default:"")))
    [#if units.len()>1 {[#(i+1). ]}#if en and e!=none {e.name_en}else{u}]
  }).join(if en {"; "}else{"；"})
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:25mm,numbering:"1",number-align:bottom+center)
  set text(font:zh-serif,lang:"zh",size:12pt,top-edge:12pt,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:6pt,spacing:6pt,justify:true)
  let row(c,size:12pt,font:zh-serif,weight:"regular",style:"normal",pos:left,above:0pt,below:6pt,sticky:false)=block(width:100%,above:above,below:below,sticky:sticky,{
    set text(font:font,size:size,weight:weight,style:style,top-edge:size,bottom-edge:0pt)
    set par(first-line-indent:0pt,leading:6pt,spacing:6pt,justify:pos==left)
    align(pos,c)
  })
  row(meta.title,font:zh-strong,size:18pt,weight:"bold",pos:center,below:10pt,sticky:true)
  if authors.len()>0 {row(authors-text(),pos:center,sticky:true)}
  if units.len()>0 {row([（#units-text()）],size:10.5pt,pos:center)}
  if has(slot("abstract")) {row([*摘要：*#slot("abstract")])}
  if meta.keywords_list.len()>0 {row([*关键词：*#meta.keywords_list.join("；")],size:10.5pt)}
  if has(field("title_en")) or has(slot("abstract-en")) or meta.keywords_en_list.len()>0 or authors.any(oni-a => oni-a.at("name_en", default: "") not in (none, "")) {
    if has(field("title_en")) {row(field("title_en"),font:latin-serif,size:16pt,weight:"bold",pos:center,above:6pt,sticky:true)}
    if authors.any(oni-a => oni-a.at("name_en", default: "") not in (none, "")) {row(authors-text(en:true),font:latin-serif,pos:center,sticky:true)}
    if units.len()>0 and (authors.any(oni-a => oni-a.at("name_en", default: "") not in (none, "")) or authors.any(oni-a => oni-a.at("affiliation_list", default: ()).any(oni-u => oni-u.at("name_en", default: "") not in (none, "")))) {row([(#units-text(en:true))],font:latin-serif,style:"italic",size:10.5pt,pos:center)}
    if has(slot("abstract-en")) {row([*Abstract:* #slot("abstract-en")],font:latin-serif)}
    if meta.keywords_en_list.len()>0 {row([*Keywords:* #meta.keywords_en_list.join("; ")],font:latin-serif,size:10.5pt)}
  }
  if named and ("author_bio","corresponding_bio","funding").any(k=>has(field(k))) {
    footnote(numbering:n=>[],{
      set text(size:9pt)
      set par(first-line-indent:0pt,leading:3pt,spacing:3pt)
      for (k,label) in (("author_bio","第一作者"),("corresponding_bio","通信作者"),("funding","基金项目")) {
        if has(field(k)) {block([#label：#field(k)])}
      }
    })
    counter(footnote).update(0)
  }
  set heading(numbering:"1.1",supplement:[节])
  show heading:set text(font:zh-strong,weight:"bold",size:12pt)
  show heading:set par(first-line-indent:0pt,justify:false)
  show heading:set block(above:6pt,below:6pt,sticky:true)
  show heading.where(level:1):set text(size:14pt)
  set figure(numbering:"1",gap:4pt)
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.where(kind:table):set figure.caption(position:top)
  set figure.caption(separator:h(.5em))
  show figure.caption:set text(font:zh-serif,size:10.5pt)
  show figure.caption:set par(first-line-indent:0pt,leading:4.5pt,justify:false)
  show figure.caption:set align(center)
  show figure:set block(above:6pt,below:6pt)
  set table(align:left+top)
  show table.cell:set text(size:10.5pt)
  show table.cell:set par(first-line-indent:0pt,leading:4.5pt,spacing:4.5pt,justify:false)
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
  if named and has(slot("acknowledgements")) {row([*致谢：*#slot("acknowledgements")])}
  if named and has(field("ethics_statement")) {row([*伦理声明：*#field("ethics_statement")])}
  if named and has(field("author_contributions")) {row([*作者贡献：*#field("author_contributions")])}
  if has(field("conflict_statement")) {row([*利益冲突：*#field("conflict_statement")])}
  let manual=slot("bib_manual")
  let refs=slot("bibliography")
  if has(refs) {
    row([参考文献],font:zh-strong,weight:"bold",above:6pt,sticky:true)
    render-bib(refs,size:10.5pt,leading:4.5pt,entry-spacing:4.5pt)
  }
}
