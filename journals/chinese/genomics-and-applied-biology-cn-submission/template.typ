#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta:(:),slots:(:)) = {
  show: oni-academic-defaults.with(continued:(none,"续表","续表"))
  show: oni-figures.with(translated:(image:[Figure],table:[Table]),layout:p=>{
    let caption=block(width:100%,sticky:p.above,align(center,p.captions))
    if p.above {
      p.words
      caption
      p.body
      if p.note!=none {block(width:100%,above:3pt,align(left,p.note))}
    }else{
      p.body
      if p.note!=none {block(width:100%,above:3pt,align(left,p.note))}
      caption
    }
    p.footnotes
  })
  let m(k)=meta.at(k,default:"")
  let s(k)=slots.at(k,default:none)
  let has(v)=v not in (none,"",[],[ ])
  let named=not meta.is_blind
  let people=if named {meta.authors}else{()}
  let aff=people.map(a=>a.affiliation_list).flatten()
  let units=aff.map(u=>u.name).filter(has).dedup()
  let authors(en:false)=people.filter(a => not en or a.at("name_en", default: "") not in (none, "")).map(a=>{
    let nums=a.affiliation_list.map(u=>u.name).filter(n=>n in units).dedup().map(n=>str(units.position(v=>v==n)+1))
    [#if en and has(a.at("name_en",default:"")) {a.name_en}else{a.name}#if nums.len()>0 or a.at("corresponding",default:false) {super([#nums.join(",")#if a.at("corresponding",default:false) {text("*")}])}]
  }).join("　")
  let institute(en:false)=units.enumerate().map(((i,u))=>{
    let v=aff.find(x=>x.name==u and has(x.at("name_en",default:"")))
    [#(i+1) #if en and v!=none {v.name_en}else{u}]
  }).join(if en {"; "}else{"；"})
  let contacts=people.filter(a=>a.at("corresponding",default:false))
  let emails=contacts.map(a=>a.at("email",default:"")).filter(has).dedup()
  set document(title:meta.title,author:people.map(a=>a.name))
  set page(paper:"a4",margin:(top:35.5mm,bottom:35.5mm,left:20mm,right:20mm),numbering:"1",number-align:bottom+center)
  set text(font:zh-serif,size:10.5pt,lang:"zh",top-edge:10.5pt,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:3pt,spacing:3pt,justify:true)
  let row(body,size:10.5pt,font:zh-serif,weight:"regular",above:0pt,below:3pt,sticky:false)=block(width:100%,above:above,below:below,sticky:sticky,{
    set text(font:font,size:size,weight:weight,top-edge:size,bottom-edge:0pt)
    set par(first-line-indent:0pt,leading:3pt,spacing:3pt,justify:false)
    body
  })
  let typ=m("article_type")
  let category=if typ=="review" {("综述","Review")}else if typ=="education" {("教学教改","Education")}else{("研究论文","Research Article")}
  row(category.first(),size:12pt)
  row(category.last(),size:12pt,font:latin-serif)
  row(meta.title,size:18pt,font:zh-strong,weight:"bold",above:13.5pt,below:13.5pt,sticky:true)
  if people.len()>0 {row(authors(),size:12pt,font:zh-kai,sticky:true)}
  if units.len()>0 {row(institute(),size:9pt)}
  if emails.len()>0 {row([\* #if contacts.len()>1 {[共同通信作者]}else{[通信作者]}，#emails.join("；")],size:9pt)}
  if has(s("abstract")) {row([#text(font:zh-strong,weight:"bold")[摘 要]　#s("abstract")],size:9pt,font:zh-fangsong)}
  if meta.keywords_list.len()>0 {row([#text(font:zh-strong,weight:"bold")[关键词]　#meta.keywords_list.join("；")],size:9pt,font:zh-fangsong)}
  if has(m("title_en")) {row(m("title_en"),size:14pt,font:latin-sans,weight:"bold",above:6pt,sticky:true)}
  if people.any(oni-a => oni-a.at("name_en", default: "") not in (none, "")) {row(authors(en:true),font:latin-serif,sticky:true)}
  if units.len()>0 and (people.any(oni-a => oni-a.at("name_en", default: "") not in (none, "")) or people.any(oni-a => oni-a.at("affiliation_list", default: ()).any(oni-u => oni-u.at("name_en", default: "") not in (none, "")))) {row(institute(en:true),size:9pt,font:latin-serif)}
  if emails.len()>0 {row([\* #if contacts.len()>1 {[Co-corresponding authors]}else{[Corresponding author]}, #emails.join("; ")],size:9pt,font:latin-serif)}
  if has(s("abstract-en")) {row([#strong[Abstract]　#s("abstract-en")],size:9pt,font:latin-serif)}
  if meta.keywords_en_list.len()>0 {row([#strong[Keywords]　#meta.keywords_en_list.join("; ")],size:9pt,font:latin-serif)}
  if named and ("funding","citation_information","corresponding_bio").any(k=>has(m(k))) {
    let info=block(width:100%,{
      set text(size:8pt)
      line(length:35%,stroke:.4pt)
      if has(m("funding")) {row([基金项目：#m("funding")],size:8pt)}
      if has(m("citation_information")) {row([引用格式：#m("citation_information")],size:8pt)}
      if has(m("corresponding_bio")) {row([通信作者简介：#m("corresponding_bio")],size:8pt)}
    })
    context {
      if measure(info,width:170mm).height<=140pt {place(bottom,float:true,clearance:6pt,info)}
      else {info}
    }
  }
  let body=s("body")
  let first=if body==none {none}else{body.at("children",default:(body,)).find(x=>x.func()==heading and x.depth==1)}
  let intro=first!=none and first.body in ([引言],[前言],[绪论],[Introduction])
  let hnum(..args)={
    let n=args.pos()
    if intro and n.first()==1 and n.len()==1 {[]}
    else {numbering("1.1.1.1",..(if intro {(n.first()-1,)+n.slice(1)}else{n}))}
  }
  set heading(numbering:hnum,supplement:[节])
  show heading:set text(font:zh-strong,size:10.5pt,weight:"bold")
  show heading:set par(first-line-indent:0pt,justify:false)
  show heading:set block(above:6.75pt,below:6.75pt,sticky:true)
  show heading.where(level:1):set text(size:12pt)
  show heading.where(level:1):hd=>if intro and hd.body==first.body {[]}else{hd}
  set figure(numbering:"1",gap:4pt)
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.where(kind:table):set figure.caption(position:top)
  set figure.caption(separator:[　])
  show figure.caption:set text(font:zh-serif,size:9pt)
  show figure.caption:set par(first-line-indent:0pt,leading:3pt,justify:false)
  show figure:set text(size:9pt)
  show figure:set block(above:4pt,below:4pt)
  set table(align:left+top)
  show table.cell:set text(size:9pt)
  show table.cell:set par(first-line-indent:0pt,leading:3pt,spacing:3pt,justify:false)
  set math.equation(numbering:"(1)",supplement:[式],number-align:right)
  body
  if has(s("appendix")) {
    let appendix-content = s("appendix")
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
  if named and has(m("contributions")) {
    row([作者贡献],font:zh-strong,weight:"bold",above:6.75pt,sticky:true)
    m("contributions")
  }
  if named and has(s("acknowledgements")) {
    row([致谢],font:zh-strong,weight:"bold",above:6.75pt,sticky:true)
    s("acknowledgements")
  }
  let manual=s("bib_manual")
  let refs=s("bibliography")
  if has(refs) {
    row([参考文献],font:zh-strong,weight:"bold",above:6.75pt,sticky:true)
    render-bib(refs,size:9pt,leading:3pt,entry-spacing:3pt,hanging-indent:18pt)
  }
}
