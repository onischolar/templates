#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta:(:),slots:(:))={
  show: oni-academic-defaults
  show: oni-figures
  let field(k)=meta.at(k,default:"")
  let slot(k)=slots.at(k,default:none)
  let has(v)=v not in (none,"",[],[ ])
  let named=not meta.is_blind
  let people=if named {meta.authors}else{()}
  let aff=people.map(a=>a.affiliation_list).flatten()
  let units=aff.map(a=>a.name).filter(has).dedup()
  let names(en:false)=people.filter(a => not en or a.at("name_en", default: "") not in (none, "")).map(a=>{
    let idx=a.affiliation_list.map(u=>u.name).filter(x=>x in units).dedup().map(x=>str(units.position(y=>y==x)+1))
    [#if en and has(a.at("name_en",default:"")) {a.name_en}else{a.name}#if units.len()>1 and idx.len()>0 {super(idx.join(","))}]
  }).join(if en {", "}else{"　"})
  let addresses(en:false)=units.enumerate().map(((i,u))=>{
    let a=aff.find(x=>x.name==u and has(x.at("name_en",default:"")))
    [#if units.len()>1 {super(str(i+1))}#if en and a!=none {a.name_en}else{u}]
  }).join(if en {"; "}else{"；"})
  set document(title:meta.title,author:people.map(a=>a.name))
  set page(paper:"a4",margin:25mm,numbering:"1",number-align:bottom+center)
  set text(font:zh-serif,lang:"zh",size:12pt,top-edge:12pt,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:6pt,spacing:6pt,justify:true)
  let row(c,size:11pt,font:zh-serif,weight:"regular",pos:left,above:0pt,below:6pt,sticky:false)=block(width:100%,above:above,below:below,sticky:sticky,{
    set text(font:font,size:size,weight:weight,top-edge:size,bottom-edge:0pt)
    set par(first-line-indent:0pt,leading:5pt,spacing:5pt,justify:pos==left)
    align(pos,c)
  })
  row(meta.title,font:zh-strong,size:18pt,weight:"bold",below:10pt,sticky:true)
  if people.len()>0 {row(names(),size:12pt,sticky:true)}
  if units.len()>0 {row(addresses(),size:10.5pt)}
  if named {
    let cor=people.filter(a=>a.at("corresponding",default:false)).map(a=>a.name)
    if cor.len()>0 or has(field("contact_email")) or has(field("corresponding_bio")) {
      row([通信作者：#if cor.len()>0 {cor.join("，")}#if has(field("corresponding_bio")) {linebreak();field("corresponding_bio")}#if has(field("contact_email")) {[, Email: #field("contact_email")]}],size:10.5pt)
    }
    if has(field("author_bio")) {row([作者简介：#field("author_bio")],size:10pt)}
  }
  if has(slot("abstract")) {row([#strong[【摘要】] #slot("abstract")])}
  if meta.keywords_list.len()>0 {row([#strong[【关键词】] #meta.keywords_list.join("；")])}
  if named and has(field("funding")) {row([#strong[基金项目：]#field("funding")],size:10.5pt)}
  if has(field("trial_registration")) {row([#strong[临床试验注册：]#field("trial_registration")],size:10.5pt)}
  let english=has(field("title_en")) or has(slot("abstract-en")) or meta.keywords_en_list.len()>0 or people.any(oni-a => oni-a.at("name_en", default: "") not in (none, "")) or has(field("trial_registration_en")) or (named and has(field("funding_en")))
  if english {
    if has(field("title_en")) {row(field("title_en"),font:latin-serif,size:14pt,weight:"bold",above:8pt,sticky:true)}
    if people.any(oni-a => oni-a.at("name_en", default: "") not in (none, "")) {row(names(en:true),font:latin-serif,sticky:true)}
    if units.len()>0 and (people.any(oni-a => oni-a.at("name_en", default: "") not in (none, "")) or people.any(oni-a => oni-a.at("affiliation_list", default: ()).any(oni-u => oni-u.at("name_en", default: "") not in (none, "")))) {row(addresses(en:true),font:latin-serif,size:10pt)}
    if has(slot("abstract-en")) {row([#strong[[Abstract]] #slot("abstract-en")],font:latin-serif)}
    if meta.keywords_en_list.len()>0 {row([#strong[[Key words]] #meta.keywords_en_list.join("; ")],font:latin-serif)}
    if named and has(field("funding_en")) {row([#strong[Fund program: ]#field("funding_en")],font:latin-serif,size:10pt)}
    if has(field("trial_registration_en")) {row([#strong[Trial registration: ]#field("trial_registration_en")],font:latin-serif,size:10pt)}
  }
  let body=slot("body")
  let first=if body==none {none}else{body.at("children",default:(body,)).find(x=>x.func()==heading and x.depth==1)}
  let intro=first!=none and first.body in ([引言],[前言],[绪论],[Introduction])
  set heading(numbering:(..args)=>{
    let n=args.pos()
    if intro and n.first()==1 and n.len()==1 {[]}
    else {
      let k=n.last()
      if n.len()==1 {numbering("一、",if intro{k - 1}else{k})}
      else if n.len()==2 {numbering("（一）",k)}
      else if n.len()==3 {numbering("1.",k)}
      else {numbering("（1）",k)}
    }
  },supplement:[节])
  show heading:set block(above:8pt,below:6pt,sticky:true)
  show heading:set text(font:zh-strong,size:12pt,weight:"bold")
  show heading:set par(first-line-indent:0pt,justify:false)
  show heading.where(level:1):set text(size:14pt)
  set figure(numbering:"1",gap:4pt)
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.where(kind:table):set figure.caption(position:top)
  set figure.caption(separator:h(.5em))
  show figure.caption:set text(font:zh-strong,size:10.5pt,weight:"regular")
  show figure.caption:set par(first-line-indent:0pt,leading:4pt,justify:false)
  show figure.caption:set align(center)
  show figure:set block(above:7pt,below:7pt)
  set table(align:left+top)
  show table.cell:set text(size:10.5pt)
  show table.cell:set par(first-line-indent:0pt,leading:4pt,spacing:4pt,justify:false)
  set math.equation(numbering:"(1)",supplement:[式])
  body
  if has(slot("appendix")) {context{
      let prior-head=counter(heading).get()
      let prior-fig=counter(figure.where(kind:image)).get()
      let prior-tab=counter(figure.where(kind:table)).get()
      let prior-eq=counter(math.equation).get()
      {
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
    }
      counter(heading).update(prior-head)
      counter(figure.where(kind:image)).update(prior-fig)
      counter(figure.where(kind:table)).update(prior-tab)
      counter(math.equation).update(prior-eq)
    }}
  if has(field("ethics")) {row([#strong[伦理声明：]#field("ethics")],above:7pt)}
  if has(field("conflict")) {row([#strong[利益冲突：]#field("conflict")])}
  if named and has(field("contributions")) {row([#strong[作者贡献声明：]#field("contributions")])}
  if named and has(slot("acknowledgements")) {row([志谢：#slot("acknowledgements")])}
  let manual=slot("bib_manual")
  let refs=slot("bibliography")
  if has(refs) {
    row([参考文献],font:zh-strong,size:12pt,weight:"bold",pos:center,above:8pt,sticky:true)
    render-bib(refs,size:10.5pt,leading:5pt,entry-spacing:5pt)
  }
  // The editorial manuscript puts native figures and tables in the end slots.
  if has(slot("tables")) {slot("tables")}
  if has(slot("figures")) {slot("figures")}
}
