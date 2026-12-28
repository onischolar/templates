#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:), slots: (:)) = {
  let slots = if meta.is_blind { (("ethics", meta.at("anonymous_ethics", default: "")), ("consent", meta.at("anonymous_consent", default: ""))).filter(x => x.last() != "").fold(slots, (acc, pair) => acc + ((pair.first()): text(pair.last()))) } else { slots }
  show: oni-academic-defaults
  let get(k, default:"") = meta.at(k,default:default)
  let has(k) = slots.at(k,default:none) not in (none,[],[ ],"")
  let authors = if meta.is_blind { () } else { meta.authors }
  let author-name(a)={let en=a.at("name_en",default:"");if en in ("",none){a.name}else{en}}
  let unit-name(u) = {let en=u.at("name_en",default:"");if en in ("",none){u.name}else{en}}
  let units = authors.map(a=>a.affiliation_list.map(unit-name)).flatten().filter(s=>s!="").dedup()
  set document(title:meta.title,author:authors.map(author-name))
  // Offline composition before pasting into Cureus; the web portal adds its own typesetting.
  set page(paper:"a4",margin:1in,header:none,footer:context align(right,counter(page).display("1")),numbering:none)
  set text(font:latin-sans,size:11pt,top-edge:0.8em,bottom-edge:0pt,lang:"en")
  set par(first-line-indent:0pt,justify:false,leading:5.2pt,spacing:5.2pt)
  set heading(numbering:none)
  show heading.where(level:1): set block(above:14pt,below:5.2pt,sticky:true)
  show heading.where(level:2): set block(above:14pt,below:5.2pt,sticky:true)
  show heading.where(level:3): set block(above:14pt,below:5.2pt,sticky:true)
  show heading.where(level:1): set text(size:13pt,weight:"bold")
  show heading.where(level:2): set text(size:11pt,weight:"bold")
  show heading.where(level:3): set text(size:11pt,weight:"regular",style:"italic")
  show heading.where(level:4): h => text(weight:"regular")[#h.body: ]
  show ref: r=>if r.element!=none and r.element.func()==heading and r.element.numbering==none {link(r.target,r.element.body)}else{r}
  // The guide disallows bulleted lists and footnote apparatus. Preserve their prose as paragraphs and inline notes.
  show list: l=>l.children.map(c=>c.body).join(parbreak())
  show footnote: it=>[ (#it.body)]
  set footnote.entry(separator:none,clearance:0pt,gap:0pt)
  show footnote.entry: it=>[]
  set figure(numbering:"1",gap:6pt)
  set figure.caption(separator:[: ])
  show figure.where(kind:table): f => {
    set figure.caption(position:bottom)
    let nodes=if f.body.func()==[].func(){f.body.children}else{(f.body,)}
    let j=nodes.position(c=>c.func()==table)
    if f.placement==none and f.caption!=none and j!=none and not nodes.at(j).children.any(c=>c.func()==table.footer) and nodes.at(j).children.any(c=>c.func()==table.header) {
      let t=nodes.at(j)
      let fields=t.fields()
      let cells=fields.remove("children")
      let n=cells.find(c=>c.func()==table.header).children.len()
      show block:set block(breakable:true)
      show table:it=>it
      block(width:100%,breakable:true,{
        set align(left)
        for (i,node) in nodes.enumerate() {
          if i==j {
            let last-row=if cells.len()>=n and cells.slice(cells.len()-n).all(c=>c.func()!=table.header and c.func()!=table.hline and c.func()!=table.vline){cells.slice(cells.len()-n)}else{()}
            let rows=cells.slice(0,cells.len()-last-row.len())
            table(..fields,..rows,table.footer(repeat:false,..last-row,table.cell(colspan:n,stroke:(top:.5pt+rgb("#b7b7b7"),bottom:none,left:none,right:none),fill:none,inset:(top:f.gap,left:0pt,right:0pt,bottom:6pt),align:left+top,f.caption)))
          }else{node}
        }
      })
    }else{
      show block:set block(breakable:true)
      block(width:100%,breakable:true,f)
    }
  }
  show figure.where(kind:image): set figure.caption(position:bottom)
  show figure: set block(above:14pt,below:14pt)
  show figure.caption: c=>block(width:100%,align(left,c))
  set table(align:left+top,inset:(x:5pt,y:4pt),stroke:.5pt+rgb("#b7b7b7"),fill:(_,y)=>if calc.odd(y){rgb("#f3f3f3")}else{none})
  show table.cell: set par(first-line-indent:0pt,leading:5.2pt,spacing:5.2pt)
  set math.equation(numbering:"(1)")
  let types=(original:"Original Article",review:"Review Article",case:"Case Report",technical:"Technical Report",editorial:"Editorial")
  block(width:100%,below:7pt,text(size:10pt,types.at(get("article_type",default:"original"),default:"Original Article")))
  block(width:100%,below:10pt,text(size:16pt,weight:"bold",meta.title))
  if authors.len()>0{
    block(width:100%,below:5.2pt,{
      for (i,a) in authors.enumerate(){
        if i>0{[, ]}
        author-name(a)
        let nums=a.affiliation_list.map(u=>units.position(s=>s==unit-name(u))).filter(n=>n!=none).map(n=>str(n+1)).dedup()
        if nums.len()>0{super(nums.join(","))}
      }
    })
    for (i,u) in units.enumerate(){block(width:100%)[#str(i+1). #u]}
    let idx=get("corresponding_index",default:none)
    let mail-authors=authors.enumerate().filter(((i,a))=>a.at("email",default:"") not in ("",none))
    let chosen=if idx!=none and idx>=1 and idx<=authors.len(){authors.at(int(idx)-1)}else if mail-authors.len()==1{mail-authors.first().last()}else{none}
    if chosen!=none{
      [*Corresponding author:* #author-name(chosen)#if chosen.at("email",default:"") not in ("",none){[, #chosen.email]}]
      parbreak()
    }
  }
  if has("abstract"){heading[Abstract];slots.abstract;parbreak()}
  if get("categories")!=""{[*Categories:* #get("categories")];parbreak()}
  if get("keywords")!=""{[*Keywords:* #get("keywords")];parbreak()}
  set par(spacing: 11.2pt)
  oni-run-in-headings(slots.at("body", default: []), levels: (4,))
  if has("appendix"){heading[Appendices];oni-run-in-headings(slots.appendix, levels: (4,))}
  if not meta.is_blind and has("author-contributions"){heading[Author contributions];slots.at("author-contributions")}
  if has("ethics"){heading[Ethics statement];slots.ethics}
  if has("consent"){heading[Consent];slots.consent}
  if not meta.is_blind and has("competing-interests"){heading[Conflicts of interest];slots.at("competing-interests")}
  if not meta.is_blind and has("funding"){heading[Funding];slots.funding}
  if not meta.is_blind and has("acknowledgements"){heading[Acknowledgments];slots.acknowledgements}
  if has("bibliography") or slots.at("bib_entries",default:()).len()>0{
    heading[References]
    render-bib(slots.at("bibliography",default:[]),size:11pt,hanging-indent:1.5em,leading:5.2pt,entry-spacing:5.2pt)
  }
}
