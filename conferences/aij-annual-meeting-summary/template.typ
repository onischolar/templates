#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:), slots:(:)) = {
  show: oni-academic-defaults
  let s(k) = slots.at(k, default: none)
  let g(k,d:"") = meta.at(k,default:d)
  let has(x) = x not in (none,[],[ ],"",())
  let named = not meta.is_blind
  let authors = if named { meta.authors } else { () }
  let units(a) = a.at("affiliation_list",default:()).filter(u=>has(u.name))
  let orgs=authors.map(units).flatten().dedup(key:u=>u.name)
  let ord(a)=units(a).map(u=>str(orgs.position(o=>o.name==u.name)+1))
  let en-authors=authors.filter(a=>has(a.at("name_en",default:"")))
  let eauthor(a)=a.at("name_en",default:"")
  let presenter=g("presenter_index",d:1)
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:(top:25mm,bottom:22mm,left:15mm,right:15mm),columns:2,numbering:none)
  let japanese-face = latin-text + cjk-faces.ja.serif
  let english-footer = block(width:100%,{
    set text(font:japanese-face,size:9pt)
    set par(first-line-indent:0pt,leading:3pt,spacing:3pt)
    line(length:100%,stroke:.5pt)
    grid(columns:(1fr,1fr),align:(left,right),column-gutter:6mm,
      g("title_en"),en-authors.map(eauthor).join(", "))
  })
  let affiliations = block(width:100%,{
    set text(font:japanese-face,size:9pt)
    set par(first-line-indent:0pt,leading:3pt,spacing:3pt)
    line(length:100%,stroke:.5pt)
    grid(columns:(1fr,1fr),align:(left,left),column-gutter:6mm,
      ..orgs.enumerate().map(((i,u))=>(
        [#("*"*(i+1)) #u.name],
        if has(u.at("name_en",default:"")) {[#("*"*(i+1)) #u.name_en]} else {[]}
      )).flatten())
  })
  set columns(gutter:6mm)
  set text(font:japanese-face,size:9.5pt,lang:"ja",top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:1em,all:true),justify:true,leading:4.5pt,spacing:4.5pt)
  set heading(numbering:"1.1")
  show heading:set text(font:latin-text+cjk-faces.ja.sans,size:9.5pt,weight:"bold")
  show heading:set par(first-line-indent:0pt)
  show heading:set block(above:6pt,below:4pt,sticky:true)
  show heading.where(level:3):set align(center)
  set math.equation(numbering:"(1)")
  set figure(gap:4pt)
  show figure.caption:set text(size:9pt)
  show figure.caption:set par(first-line-indent:0pt,justify:false)
  show figure.caption.where(position:top):set block(sticky:true)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:image):set figure(supplement:[図])
  show figure.where(kind:table):set figure(supplement:[表])
  show table:set text(size:9pt)
  set table(inset:3pt)
  show table.cell:set par(first-line-indent:0pt,leading:3pt,spacing:3pt)
  place(top,scope:"parent",float:true,{
    set par(first-line-indent:0pt,justify:false,leading:4.5pt,spacing:4.5pt)
    block(width:100%,above:0pt,below:7pt,text(size:11pt,meta.title))
    let memberships=g("member_types").split(",")
    align(right,stack(spacing:3pt,..authors.enumerate().map(((i,a))=>{
      let membership=memberships.at(i,default:"")
      let stars=units(a).map(u=>"*"*(orgs.position(t=>t.name==u.name)+1)).join(",")
      [#membership #if i+1==presenter [○]#a.name#if has(stars){super(stars)}]
    })))
    if meta.keywords_list.len()>0 {
      v(4pt)
      grid(columns:(33mm,33mm,33mm),column-gutter:1mm,row-gutter:3pt,
        ..meta.keywords_list)
    }
    v(6pt)
  })
  if has(g("title_en")) or en-authors.len()>0 {
    place(bottom,scope:"parent",float:true,english-footer)
  }
  if has(s("abstract")) {s("abstract");parbreak()}
  slots.body
  if named and has(s("acknowledgements")) {heading(numbering:none)[謝辞];s("acknowledgements")}
  if has(s("bib_manual")) or has(s("bibliography")) {
    heading(numbering:none)[参考文献]
    if has(s("bibliography")) {render-bib(s("bibliography"),size:9pt,leading:4pt,entry-spacing:4pt)}
    else if has(s("bib_manual")) {render-bib(s("bib_manual"),size:9pt,leading:4pt,entry-spacing:4pt)}
  }
  if has(s("appendix")) {
    counter(heading).update(0)
    set heading(numbering:"A.1",supplement:[付録])
    s("appendix")
  }
  if orgs.len()>0 {
    context {
      let h=measure(block(width:180mm,affiliations)).height
      if h < 180mm {
        place(bottom,scope:"parent",float:true,affiliations)
      } else {
        // A very long list may paginate; never truncate the affiliations at the paper edge.
        affiliations
      }
    }
  }
}
