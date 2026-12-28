#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta:(:),slots:(:))={
  let meta = {
    let out = meta
    if meta.is_blind {
      for (key, safe) in (("ethics","anonymous_ethics"), ("conflict","anonymous_conflict"),) { out.insert(key, meta.at(safe, default: "")) }
    }
    out
  }
  show: oni-academic-defaults
  show: oni-caption-en-above
  show: oni-figures.with(translated:(image:[Fig.],table:[Tab.]))
  let field(k)=meta.at(k,default:"")
  let slot(k)=slots.at(k,default:none)
  let has(v)=v not in (none,"",[],[ ])
  let named=not meta.is_blind
  let people=if named {meta.authors}else{()}
  let aff=people.map(a=>a.affiliation_list).flatten()
  let units=aff.map(a=>a.name).filter(has).dedup()
  let names(en:false)=people.filter(a => not en or a.at("name_en", default: "") not in (none, "")).map(a=>{
    let idx=a.affiliation_list.map(u=>u.name).filter(x=>x in units).dedup().map(x=>str(units.position(y=>y==x)+1))
    let cor=a.at("corresponding",default:false)
    [#if en and has(a.at("name_en",default:"")) {a.name_en}else{a.name}#if idx.len()>0 or cor {super([#idx.join(",")#if cor {text("*")}])}]
  }).join(if en {", "}else{"，"})
  let addresses(en:false)=units.enumerate().map(((i,u))=>{
    let a=aff.find(x=>x.name==u and has(x.at("name_en",default:"")))
    [#(i+1). #if en and a!=none {a.name_en}else{u}]
  }).join(if en {"; "}else{"；"})
  let frame=(paper:"a4",margin:(x:21mm,y:22mm),numbering:"1",number-align:bottom+center)
  set document(title:meta.title,author:people.map(a=>a.name))
  set page(..frame,columns:2)
  set columns(gutter:6mm)
  set text(font:zh-serif,lang:"zh",size:10.5pt,top-edge:10.5pt,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:4.5pt,spacing:4.5pt,justify:true)
  let row(c,size:10pt,font:zh-serif,weight:"regular",pos:left,above:0pt,below:4pt,sticky:false)=block(width:100%,above:above,below:below,sticky:sticky,{
    set text(font:font,size:size,weight:weight,top-edge:size,bottom-edge:0pt)
    set par(first-line-indent:0pt,leading:4pt,spacing:4pt,justify:pos==left)
    align(pos,c)
  })
  let front={
    row(meta.title,font:zh-strong,size:18pt,weight:"bold",below:9pt,sticky:true)
    if people.len()>0 {row(names(),size:11pt,sticky:true)}
    if units.len()>0 {row([#strong[作者单位：]#addresses()],size:9.5pt)}
    if named {
      if has(field("author_bio")) {row([作者简介：#field("author_bio")],size:9pt)}
      if has(field("corresponding_bio")) {row([通信作者：#field("corresponding_bio")],size:9pt)}
      if has(field("contact_email")) {row([E-mail: #field("contact_email")],size:9pt)}
      if has(field("funding")) {row([基金项目：#field("funding")],size:9.5pt)}
    }
    if has(slot("abstract")) {row([#strong[［摘要］] #slot("abstract")])}
    if meta.keywords_list.len()>0 {row([#strong[［关键词］] #meta.keywords_list.join("；")])}
    let english=has(field("title_en")) or has(slot("abstract-en")) or meta.keywords_en_list.len()>0 or people.any(oni-a => oni-a.at("name_en", default: "") not in (none, "")) or (named and has(field("funding_en")))
    if english {
      if has(field("title_en")) {row(field("title_en"),font:latin-serif,size:13pt,weight:"bold",above:7pt,sticky:true)}
      if people.any(oni-a => oni-a.at("name_en", default: "") not in (none, "")) {row(names(en:true),font:latin-serif,size:10pt,sticky:true)}
      if units.len()>0 and (people.any(oni-a => oni-a.at("name_en", default: "") not in (none, "")) or people.any(oni-a => oni-a.at("affiliation_list", default: ()).any(oni-u => oni-u.at("name_en", default: "") not in (none, "")))) {row(addresses(en:true),font:latin-serif,size:9pt)}
      if named and has(field("funding_en")) {row([#strong[ACKNOWLEDGMENTS ]#field("funding_en")],font:latin-serif,size:9pt)}
      if has(slot("abstract-en")) {row([#strong[[Abstract]] #slot("abstract-en")],font:latin-serif)}
      if meta.keywords_en_list.len()>0 {row([#strong[[Keywords]] #meta.keywords_en_list.join("; ")],font:latin-serif)}
    }
  }
  let body=slot("body")
  context {
    if not has(body) or measure(front,width:168mm).height>550pt {
      set page(..frame,columns:1)
      front
    }else {place(top,scope:"parent",float:true,clearance:8pt,front)}
  }
  let first=if body==none {none}else{body.at("children",default:(body,)).find(x=>x.func()==heading and x.depth==1)}
  let intro=first!=none and first.body in ([引言],[前言],[绪论],[Introduction])
  set heading(numbering:(..args)=>{
    let n=args.pos()
    numbering("1.1.1.1",..(if intro {(n.first()-1,)+n.slice(1)}else{n}))
  },supplement:[节])
  show heading:set block(sticky:true,above:6pt,below:6pt)
  show heading:set text(font:zh-strong,size:10.5pt,weight:"bold")
  show heading:set par(first-line-indent:0pt,justify:false)
  show heading.where(level:1):set text(size:12pt)
  set figure(numbering:"1",gap:4pt)
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.where(kind:table):set figure.caption(position:top)
  set figure.caption(separator:h(.5em))
  show figure.caption:set text(font:zh-serif,size:9pt)
  show figure.caption:set par(first-line-indent:0pt,leading:3pt,justify:false)
  show figure.caption:set align(center)
  show figure:set block(above:6pt,below:6pt)
  set table(align:left+top)
  show table.cell:set text(size:9pt)
  show table.cell:set par(first-line-indent:0pt,leading:3pt,spacing:3pt,justify:false)
  set math.equation(numbering:"(1)",supplement:[式],number-align:right)
  body
  if has(slot("appendix")) {
    let appendix-content = slot("appendix")
    context {
      let heading-before = counter(heading).get()
      let image-before = counter(figure.where(kind:image)).get()
      let table-before = counter(figure.where(kind:table)).get()
      let equation-before = counter(math.equation).get()
      counter(heading).update(0)
      counter(figure.where(kind:image)).update(0)
      counter(figure.where(kind:table)).update(0)
      counter(math.equation).update(0)
      {
        let appendix-number(..nums) = {
          let ns = nums.pos()
          if ns.len() == 1 { "附录 "+numbering("A",ns.first()) }
          else { numbering("A.1",..ns) }
        }
        let appendix-item-number(n) = numbering("A",calc.max(1,counter(heading).get().first()))+str(n)
        set heading(numbering:appendix-number,supplement:[附录])
        set figure(numbering:appendix-item-number)
        show figure.where(kind:image):set figure(numbering:appendix-item-number)
        show figure.where(kind:table):set figure(numbering:appendix-item-number)
        set math.equation(numbering:n=>"("+appendix-item-number(n)+")")
        show math.equation.where(block:true):set math.equation(numbering:n=>"("+appendix-item-number(n)+")")
        show heading.where(level:1): h=>{
          counter(figure.where(kind:image)).update(0)
          counter(figure.where(kind:table)).update(0)
          counter(math.equation).update(0)
          h
        }
        let appendix-children=appendix-content.fields().at("children",default:(appendix-content,))
        if not appendix-children.any(x=>x.func()==heading and x.fields().at("depth",default:0)==1) {
          heading(numbering:none)[附录 A]
        }
        appendix-content
      }
      counter(heading).update(heading-before)
      counter(figure.where(kind:image)).update(image-before)
      counter(figure.where(kind:table)).update(table-before)
      counter(math.equation).update(equation-before)
    }
  }
  if named and has(slot("acknowledgements")) {row([致谢：#slot("acknowledgements")],above:7pt)}
  if has(field("ethics")) {row([#strong[伦理声明：]#field("ethics")],size:9.5pt)}
  if has(field("conflict")) {row([#strong[利益冲突声明：]#field("conflict")],size:9.5pt)}
  if named and has(field("contributions")) {row([#strong[作者贡献声明：]#field("contributions")],size:9.5pt)}
  let manual=slot("bib_manual")
  let refs=slot("bibliography")
  if has(refs) {
    row([参考文献],font:zh-strong,weight:"bold",size:10.5pt,above:7pt,sticky:true)
    render-bib(refs,size:9pt,leading:3.5pt,entry-spacing:3.5pt)
  }
}
