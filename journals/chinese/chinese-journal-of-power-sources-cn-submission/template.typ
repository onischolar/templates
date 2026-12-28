#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta:(:),slots:(:))={
  show: oni-academic-defaults
  show: oni-figures
  let m(k)=meta.at(k,default:"")
  let s(k)=slots.at(k,default:none)
  let good(v)=v not in (none,"",[],[ ])
  let signed=not meta.is_blind
  let authors=if signed {meta.authors}else{()}
  let records=authors.map(a=>a.affiliation_list).flatten()
  let units=records.map(u=>u.name).filter(good).dedup()
  let english-authors = authors.filter(a => good(a.at("name_en", default: "")))
  let author-text(en:false)=(if en { english-authors } else { authors }).map(a=>{
    let ids=a.affiliation_list.map(u=>u.name).filter(n=>n in units).dedup().map(n=>str(units.position(v=>v==n)+1))
    [#if en and good(a.at("name_en",default:"")) {a.name_en}else{a.name}#if units.len()>1 and ids.len()>0 {super(ids.join(","))}#if a.at("corresponding",default:false) {if en {[(Corresponding)]}else{[（通讯）]}}]
  }).join(if en {", "}else{[，]})
  let affiliation(en:false)=units.enumerate().map(((i,u))=>{
    let v=records.find(a=>a.name==u and good(a.at("name_en",default:"")))
    [#if units.len()>1 [#(i+1). ]#if en and v!=none {v.name_en}else{u}]
  }).join(if en {"; "}else{"；"})
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:(x:25mm,y:25mm),numbering:"1",number-align:center+bottom)
  set text(font:zh-serif,size:10.5pt,lang:"zh",top-edge:10.5pt,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:5pt,spacing:5pt,justify:true)
  let field(c,font:zh-serif,size:10.5pt,weight:"regular",pos:left,above:0pt,below:5pt,sticky:false)=block(width:100%,above:above,below:below,sticky:sticky,{
    set text(font:font,size:size,weight:weight,top-edge:size,bottom-edge:0pt)
    set par(first-line-indent:0pt,leading:5pt,spacing:5pt,justify:pos==left)
    align(pos,c)
  })
  if signed and (authors.len()>0 or ("postal_contact","postal_code","contact_phone","contact_email").any(k=>good(m(k)))) {
    let email=if good(m("contact_email")) {m("contact_email")}else{authors.map(a=>a.at("email",default:"")).filter(good).join("；")}
    let wrap-email=if not good(email) {[]}else{str(email).replace(regex("[@._+-]"),it=>it.text+"\u{200b}")}
    field([作者信息登记表],font:zh-strong,size:12pt,pos:center,below:6pt,sticky:true)
    block(width:100%,above:0pt,below:12pt,{
      set text(font:zh-serif,size:9.5pt)
      set par(first-line-indent:0pt,leading:4pt,spacing:4pt,justify:false)
      table(columns:(1.1fr,1.6fr,.95fr,1.2fr,1.6fr,2.2fr),stroke:.5pt,inset:4pt,align:left+top,
        table.header(
          table.cell(align:center)[作者姓名],
          table.cell(align:center)[通讯地址],
          table.cell(align:center)[邮政编码],
          table.cell(align:center)[联系电话],
          table.cell(align:center)[E-mail],
          table.cell(align:center)[文章题目],
        ),
        [#authors.map(a=>a.name).join("、")],[#m("postal_contact")],[#m("postal_code")],[#m("contact_phone")],[#wrap-email],[#meta.title],
      )
    })
  }
  field(meta.title,font:zh-strong,size:18pt,pos:center,sticky:true,below:9pt)
  if authors.len()>0 {field(author-text(),font:zh-serif,size:11pt,pos:center,sticky:true)}
  if units.len()>0 {field([（#affiliation()）],size:10pt,pos:center)}
  if signed and good(m("funding")) {
    footnote(numbering:n=>[],{
      set text(font:zh-serif,size:9pt)
      set par(first-line-indent:0pt,leading:4pt,spacing:4pt,justify:false)
      [基金项目：#m("funding")]
    })
    counter(footnote).update(0)
  }
  if good(s("abstract")) {field([#text(font:zh-strong)[摘要：]#s("abstract")])}
  if meta.keywords_list.len()>0 {field([#text(font:zh-strong)[关键词：]#meta.keywords_list.join("；")])}
  if good(m("classification")) {field([中图分类号：#m("classification")],size:9.5pt)}
  if good(m("title_en")) or good(s("abstract-en")) or meta.keywords_en_list.len()>0 or english-authors.len() > 0 {
    if good(m("title_en")) {field(m("title_en"),font:latin-serif,size:14pt,weight:"bold",pos:center,above:8pt,sticky:true)}
    if english-authors.len() > 0 {field(author-text(en:true),font:latin-serif,size:10.5pt,pos:center,sticky:true)}
    if units.len()>0 and (english-authors.len() > 0 or records.any(a => good(a.at("name_en", default: "")))) {field(affiliation(en:true),font:latin-serif,size:10pt,pos:center)}
    if good(s("abstract-en")) {field([*Abstract:* #s("abstract-en")],font:latin-serif)}
    if meta.keywords_en_list.len()>0 {field([*Key words:* #meta.keywords_en_list.join("; ")],font:latin-serif)}
  }
  set heading(numbering:"1.1.1",supplement:[节])
  show heading:set text(font:zh-strong,size:10.5pt)
  show heading.where(level:1):set text(size:12pt)
  show heading:set par(first-line-indent:0pt,justify:false)
  show heading:set block(above:8pt,below:5pt,sticky:true)
  set figure(numbering:"1",gap:6pt)
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表],gap:6pt)
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.where(kind:table):set figure.caption(position:top)
  set figure.caption(separator:h(.5em))
  show figure.caption:set text(font:zh-serif,size:9.5pt)
  show figure.caption:set par(first-line-indent:0pt,leading:4pt,justify:false)
  show figure.caption:set align(center)
  show figure:set block(above:6pt,below:6pt)
  set table(align:left+top,stroke:.5pt)
  set table.cell(stroke:.5pt)
  show table.cell:set text(font:zh-serif,size:9.5pt)
  show table.cell:set par(first-line-indent:0pt,leading:4pt,spacing:4pt,justify:false)
  set math.equation(numbering:"(1)",supplement:[式])
  s("body")
  if good(s("appendix")) {{
      let ap-content=s("appendix")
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
  if signed and good(s("acknowledgements")) {field([致谢：#s("acknowledgements")],size:10pt)}
  if good(s("bibliography")) {
    field([参考文献],font:zh-strong,size:11pt,above:8pt,sticky:true)
    render-bib(s("bibliography"),size:9.5pt,leading:4pt,entry-spacing:4pt)
  }
  if signed and good(m("author_bio")) {field([作者简介：#m("author_bio")],size:10pt,above:6pt)}
  if signed and good(m("corresponding_info")) {field([通信作者：#m("corresponding_info")],size:10pt)}
}
