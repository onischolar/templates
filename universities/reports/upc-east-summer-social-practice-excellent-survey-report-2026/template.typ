#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults
  let m(k,d:"")={let v=meta.at(k,default:d);if v==none {d}else{v}}
  let s(k,d:[])={let v=slots.at(k,default:d);if v==none {d}else{v}}
  let has(x)=x!=[] and x!=[ ] and x!=""
  let blind=m("is_blind",d:false)
  let authors=if blind {()}else{m("authors",d:())}
  let names=authors.map(x=>x.at("name",default:"")).filter(has)
  let title=m("title")
  let subtitle=m("subtitle")
  let roman=latin-serif.slice(0,2)
  let cn=roman+zh-serif
  let chapter=state("upc-youth-chapter",1)
  let onum(n)=numbering("1.1",chapter.get(),n)
  let keywords=m("keywords_list",d:())
  let abs=s("abstract")
  let bib=s("bibliography")
  let flat(x,f:cn,z:12pt,b:false)={
    set text(font:f,size:z,top-edge:z,bottom-edge:0pt,weight:if b {"bold"}else{"regular"})
    set par(first-line-indent:0pt,leading:6pt,spacing:6pt,justify:false)
    x
  }
  set document(title:title,author:names)
  set page(paper:"a4",margin:(x:28mm,y:35mm),header:none,footer-descent:20.77mm,footer:context align(center,flat(counter(page).display("1"),f:roman,z:12pt)))
  set text(font:cn,size:12pt,lang:"zh",top-edge:12pt,bottom-edge:0pt,fill:black)
  set par(first-line-indent:0pt,leading:10pt,spacing:10pt,justify:true)
  set heading(numbering:(..ns)=>{
    let vals=ns.pos()
    if vals.len()==1 {numbering("一、",vals.first())}
    else if vals.len()==2 {numbering("1.",vals.last())}
    else if vals.len()==3 {numbering("1）",vals.last())}
    else {numbering("（1）",vals.last())}
  })
  show heading: it=>context {
    let lev=it.level
    let nums=counter(heading).at(it.location())
    if lev==1 and it.numbering!=none {
      chapter.update(nums.first())
      counter(figure.where(kind:image)).update(0)
      counter(figure.where(kind:table)).update(0)
    }
    let item=if it.numbering==none {it.body}else{[#numbering(it.numbering,..nums) #it.body]}
    let x=if lev==1{flat(item,f:zh-sans,z:16pt)}else if lev==2{flat(item,f:zh-kai,z:16pt)}else if lev==3{flat(item,z:14pt)}else{flat(item)}
    block(width:100%,sticky:true,above:(if lev < 3 {6pt} else if lev==3 {8pt} else {10pt}),below:10pt,align(left,x))
  }
  show footnote.entry:set text(font:cn,size:9pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:4pt,spacing:4pt,justify:false)
  show figure.where(kind:image):set figure(supplement:[图],numbering:onum)
  show figure.where(kind:table):set figure(supplement:[表],gap:12pt,numbering:onum,placement:none)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.caption.where(position:top):set block(sticky:true)
  show figure.caption:set text(font:zh-sans,size:12pt,top-edge:12pt,bottom-edge:0pt)
  show figure.caption:set align(center)
  show figure.caption:set par(first-line-indent:0pt,leading:5.25pt,spacing:5.25pt,justify:false)
  show figure.where(kind:image): it=>context{
    if it.placement==none {block(above:22pt,below:22pt,it)}
    else{set place(clearance:calc.max(22pt,place.clearance.to-absolute()));it}
  }
  set table(align:left+top)
  show table.cell:set text(font:cn,size:10.5pt,top-edge:10.5pt,bottom-edge:0pt)
  show figure.where(kind:table):set block(above:22pt,below:22pt,breakable:true)
  show table.cell:set par(first-line-indent:0pt,leading:5.25pt,spacing:5.25pt,justify:false)
  show table.cell: it=>{
    set align(left+top)
    set par(first-line-indent:0pt,leading:5.25pt,spacing:5.25pt,justify:false)
    it.body
  }
  show figure.where(kind:table): q=>{
    let raw=if q.body.func()==table {q.body}else if q.body.has("children"){q.body.children.find(v=>v.func()==table)}else{none}
    if raw==none {q}else{
      let tracks=raw.at("columns",default:())
      let form=repr(tracks)
      let cols=if form.starts-with("(") {calc.max(1,tracks.len())}else if form.match(regex("^[0-9]+$"))!=none {calc.max(1,int(tracks))}else{1}
      let head=raw.children.first(default:none)
      let header-items=if head!=none and head.func()==table.header {head.children}else{()}
      let area=header-items.filter(x=>x.func()!=table.hline and x.func()!=table.vline).fold(0,(total,x)=>total + if x.func()==table.cell {x.at("colspan",default:1)*x.at("rowspan",default:1)}else{1})
      let last=calc.max(0,calc.ceil(area/cols) - 1)
      let qloc=q.location()
      set table(stroke: (_,y)=>(top:if y==0{.9pt},bottom:if header-items.len()>0 and y==last{.5pt}))
      show table.cell: it=>context {
        set align(left+top)
        set par(first-line-indent:0pt,leading:5.25pt,spacing:5.25pt,justify:false)
        if header-items.len()>0 and it.y==0 and here().page()>qloc.page() and it.x+it.colspan==cols {
          let num=counter(figure.where(kind:table)).at(qloc).first()
          let prefix=numbering("1.1",chapter.at(qloc),num)
          place(right+top,dy:-17pt,box(width:92pt,align(right,flat([续表 #prefix],f:zh-sans,z:12pt))))
        }
        it.body
        if header-items.len()>0 and it.y + it.rowspan - 1 == last {v(3pt)}
      }
      block(above:22pt,below:22pt,breakable:true,{
        if q.caption!=none {block(width:100%,sticky:true,below:q.gap,align(center,q.caption))}
        set align(center)
        show block:set block(breakable:true)
        q.body
      })
    }
  }
  block(width:100%,sticky:true,below:10pt,align(center,flat(title,f:zh-sans,z:18pt)))
  if has(subtitle) {block(width:100%,sticky:true,below:10pt,align(center,flat(subtitle,f:zh-sans,z:14pt)))}
  if names.len()>0 {block(width:100%,sticky:true,below:10pt,align(center,flat(names.join("，"),f:zh-kai,z:10.5pt)))}
  if has(abs) {
    block(width:100%,sticky:true,below:8pt,align(center,flat([摘要],f:zh-sans,z:15pt)))
    {set par(first-line-indent:0pt,leading:10pt,spacing:10pt,justify:true);abs}
  }
  if keywords.len()>0 {block(width:100%,below:7pt,flat([关键词：#keywords.join("；")]))}
  s("body")
  if has(s("appendix")) {heading(numbering:none,[附录]);s("appendix")}
  if has(bib) {
    heading(numbering:none,outlined:false,[参考文献])
    render-bib(bib,size:10.5pt,leading:11.5pt,entry-spacing:11.5pt)
  }
}
