#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib, oni-bib-default

#let oni-template(meta:(:),slots:(:))={
  show: oni-academic-defaults
  show: oni-figures.with(translated:(image:[Fig.],table:[Table]))
  let field(k)=meta.at(k,default:"")
  let slot(k)=slots.at(k,default:none)
  let present(v)=v not in (none,"",[],[ ])
  let signed=not meta.is_blind
  let authors=if signed {meta.authors}else{()}
  let affiliations=authors.map(a=>a.affiliation_list).flatten()
  let units=affiliations.map(u=>u.name).filter(present).dedup()
  let english-authors = authors.filter(a => present(a.at("name_en", default: "")))
  let byline(en:false)=(if en { english-authors } else { authors }).map(a=>{
    let indices=a.affiliation_list.map(u=>u.name).filter(u=>u in units).dedup().map(u=>str(units.position(v=>v==u)+1))
    [#if en and present(a.at("name_en",default:"")) {a.name_en}else{a.name}#if units.len()>1 and indices.len()>0 {super(indices.join(","))}#if a.at("corresponding",default:false) {super("*")}]
  }).join(if en {", "}else{"，"})
  let addresses(en:false)=units.enumerate().map(((i,u))=>{
    let a=affiliations.find(v=>v.name==u and present(v.at("name_en",default:"")))
    [#if units.len()>1 {[#(i+1). ]}#if en and a!=none {a.name_en}else{u}]
  }).join(if en {"; "}else{"；"})
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:25mm,numbering:"1",number-align:bottom+center)
  set text(font:zh-serif,lang:"zh",size:10.5pt,top-edge:10.5pt,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:5.25pt,spacing:5.25pt,justify:true)
  let line(c,size:10.5pt,font:zh-serif,weight:"regular",pos:left,above:0pt,below:5.25pt,sticky:false)=block(width:100%,above:above,below:below,sticky:sticky,{
    set text(font:font,size:size,weight:weight,top-edge:size,bottom-edge:0pt)
    set par(first-line-indent:0pt,leading:5.25pt,spacing:5.25pt,justify:pos==left)
    align(pos,c)
  })
  if present(field("doi")) {line([DOI: #field("doi")],font:latin-serif,size:9pt)}
  line(meta.title,size:18pt,font:zh-strong,weight:"bold",pos:center,below:8pt,sticky:true)
  if authors.len()>0 {line(byline(),pos:center,sticky:true,size:12pt)}
  if units.len()>0 {line([（#addresses()）],size:10.5pt,pos:center)}
  if present(slot("abstract")) {line([*摘要：*#slot("abstract")])}
  if meta.keywords_list.len()>0 {line([*关键词：*#meta.keywords_list.join("；")])}
  if present(field("classification")) or present(field("document_code")) {
    line([#if present(field("classification")) [中图分类号：#field("classification")]#if present(field("document_code")) [　文献标志码：#field("document_code")]],size:9pt)
  }
  if present(field("title_en")) or present(slot("abstract-en")) or meta.keywords_en_list.len()>0 or english-authors.len() > 0 {
    if present(field("title_en")) {line(field("title_en"),font:latin-serif,size:16pt,weight:"bold",pos:center,above:8pt,sticky:true)}
    if english-authors.len() > 0 {line(byline(en:true),font:latin-serif,pos:center,sticky:true)}
    if units.len()>0 and (english-authors.len() > 0 or affiliations.any(a => present(a.at("name_en", default: "")))) {line([( #addresses(en:true) )],font:latin-serif,size:10.5pt,pos:center)}
    if present(slot("abstract-en")) {line([*Abstract:* #slot("abstract-en")],font:latin-serif)}
    if meta.keywords_en_list.len()>0 {line([*Key words:* #meta.keywords_en_list.join("; ")],font:latin-serif)}
  }
  if signed and ("received","revised","author_bio","corresponding_bio","funding").any(k=>present(field(k))) {
    footnote(numbering:n=>[],{
      set text(size:9pt)
      set par(first-line-indent:0pt,leading:3pt,spacing:3pt)
      for (k,l) in (("received","收稿日期"),("revised","改回日期"),("author_bio","作者简介"),("corresponding_bio","通信作者"),("funding","资助项目")) {
        if present(field(k)) {block([#l：#field(k)])}
      }
    })
    counter(footnote).update(0)
  }
  set heading(numbering:"1.1",supplement:[节])
  show heading:set text(font:zh-strong,weight:"bold",size:10.5pt)
  show heading:set par(first-line-indent:0pt,justify:false)
  show heading:set block(above:5.25pt,below:5.25pt,sticky:true)
  set figure(numbering:"1",gap:4pt)
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.where(kind:table):set figure.caption(position:top)
  set figure.caption(separator:[　])
  show figure.caption:set text(size:9pt,font:zh-serif)
  show figure.caption:set par(first-line-indent:0pt,leading:3pt,justify:false)
  show figure.caption:set align(center)
  show figure:set block(above:5.25pt,below:5.25pt)
  set table(align:left+top)
  show table.cell:set text(size:9pt)
  show table.cell:set par(first-line-indent:0pt,leading:3pt,spacing:3pt,justify:false)
  set math.equation(supplement:[式],numbering:"(1)")
  slot("body")
  if present(slot("appendix")) {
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
  if signed and present(slot("acknowledgements")) {line([*致谢：*#slot("acknowledgements")])}
  let manual=slot("bib_manual")
  let refs=slots.at("bib_entries",default:())
  if present(manual) or refs.len()>0 {
    line([参考文献],font:zh-strong,weight:"bold",above:6pt,sticky:true)
    if present(manual) {render-bib(manual,size:10.5pt,leading:5.25pt,entry-spacing:5.25pt)}
    if slots.at("bib_entries",default:()).any(e=>e.label!=none){
      oni-bib-default(mode:"hanging",entries:slots.bib_entries,leading:5.25pt,entry-spacing:5.25pt,hanging-indent:21pt)
    }else{
      if refs.len()>0 {
        let ordered=refs.filter(e=>e.lang!="zh").sorted(key:e=>e.order)+refs.filter(e=>e.lang=="zh").sorted(key:e=>e.order)
        oni-bib-default(mode:"hanging",entries:ordered,leading:5.25pt,entry-spacing:5.25pt,hanging-indent:21pt)
      }
    }
  }
}
