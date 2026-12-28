#import "/__oni__/prelude.typ": latin-serif, latin-sans
#import "/__oni__/bib.typ": oni-bib-default
#let oni-template(meta: (:), slots: (:)) = {
  let get(k)=meta.at(k,default:"")
  let filled(x)=x not in ("", none, [])
  let blind=get("is_blind")==true
  let authors=if blind {()} else {meta.at("authors",default:())}
  let nm(a)=if filled(a.at("name_en",default:"")) {a.name_en} else {a.name}
  let rows(a)=a.at("affiliation_list",default:()).filter(u=>filled(u.name))
  let institutions=authors.map(rows).flatten()
  let units=institutions.map(u=>u.name).dedup()
  let address(n)={
    let x=institutions.find(u=>u.name==n and filled(u.at("name_en",default:"")))
    if x==none {n} else {x.name_en}
  }
  let iscorr(a)=a.at("corresponding",default:false)==true
  let contacts=authors.filter(a=>iscorr(a) and filled(a.at("email",default:"")))
  let mail(s)=link("mailto:"+s,s.replace(regex("[@._+-]"),it=>it.text+str(sym.zws)))
  let running=get("short_title")
  let authorhead=if not blind and filled(get("running_authors")) {get("running_authors")} else {""}
  let lead=13.7pt
  let sec(c,level:1)=block(width:100%,above:if level==1 {25.6pt} else {14pt},below:15.7pt,sticky:true,{
    set par(first-line-indent:0pt,justify:false,leading:lead,spacing:lead)
    let sz=if level==1 {12pt} else {10.5pt}
    text(size:sz,top-edge:sz,bottom-edge:0pt,weight:if level==1 { "bold" } else { "regular" },
      style:if level==2 { "italic" } else { "normal" },c)
  })
  set document(title:meta.title,author:authors.map(nm))
  let has-note(x)=if x==none{false}else if x.func()==footnote{true}else if x.has("children"){x.children.any(has-note)}else if x.has("body") and x.func() not in (text,raw){has-note(x.body)}else{false}
  let reserve=if has-note(slots.body) or has-note(slots.at("appendix",default:none)){14pt}else{0pt}
  set page(paper:"us-letter",margin:(left:72pt,right:72pt,top:90pt,bottom:72pt+reserve),
    header-ascent:42.4pt,footer-descent:2.75pt+reserve,
    header:context {
      let p=counter(page).get().first()
      set text(font:latin-sans,size:9pt,top-edge:9pt,bottom-edge:0pt)
      let sh=if p==1 or not filled(running) or measure(box(text(running))).width>154pt {[]} else {running}
      let au=if not filled(authorhead) or measure(box(text(authorhead))).width>154pt {[]} else {authorhead}
      let brand=if p==1 {[JUSTC]} else {[#h(26.4pt)JUSTC]}
      block(width:100%,stroke:(bottom:.5pt),inset:(bottom:3.15pt),
        grid(columns:(1fr,1fr,1fr),brand,align(center,sh),align(right,au)))
    },
    footer:context {align(center,text(font:latin-sans,size:9pt,top-edge:9pt,bottom-edge:0pt,counter(page).display("1")))})
  set text(font:latin-serif,size:10.5pt,top-edge:10.5pt,bottom-edge:0pt,lang:"en")
  set par(first-line-indent:0pt,leading:lead,spacing:lead+12pt,justify:false)
  set heading(numbering:"1.1")
  let hnum(it)=numbering("1.1",..counter(heading).at(it.location()).slice(1))
  show heading:it=>context {sec(if it.level==1 {it.body} else {[#hnum(it). #it.body]},level:it.level)}
  set math.equation(numbering:"(1)")
  set figure(numbering:"1")
  show figure.where(kind:image):set figure(alt:"Figure content is displayed at the end of the manuscript.")
  show figure.where(kind:image):_=>metadata(none)
  show figure.where(kind:table):set figure(alt:"Table content is displayed at the end of the manuscript.")
  show figure.where(kind:table):_=>metadata(none)
  let moved(k)=k==image or k==table
  let fig-name(k,n)=[#if k==image {[Figure]} else {[Table]} #n]
  let actual(f)=counter(figure.where(kind:f.kind)).at(f.location()).first()
  let dest(k,n)=label("justc-display-"+(if k==image {"f-"} else {"t-"})+str(n))
  let rawtable=label("justc-plain-table")
  show ref:it=>context {
    let f=it.element
    if f!=none and f.func()==figure and moved(f.kind) {
      let n=actual(f)
      link(dest(f.kind,n),fig-name(f.kind,n))
    } else if f!=none and f.func()==heading {
      link(f.location(),if f.level==1 {f.body} else {hnum(f)})
    } else {it}
  }
  show footnote.entry:set text(size:9pt,top-edge:9pt,bottom-edge:0pt)
  show footnote.entry:set par(leading:5pt,spacing:5pt)
  v(11.2pt)
  block(width:100%,sticky:true,below:15.7pt,
    align(center,text(size:12pt,top-edge:12pt,bottom-edge:0pt,strong(meta.title))))
  if authors.len()>0 {
    block(width:100%,below:25.7pt,{
      set par(leading:lead,spacing:lead,justify:false)
      authors.map(a=>{
        let ids=rows(a).map(u=>u.name).dedup().map(n=>str(units.position(x=>x==n)+1)).join(",")
        let suffix=ids+if iscorr(a) {"*"} else {""}
        [#nm(a)#if suffix!="" {super(suffix)}]
      }).join(", ")
    })
    for (i,n) in units.enumerate() {block(width:100%,below:13.65pt)[#super(str(i+1)) #address(n)]}
    if contacts.len()>0 {
      block(width:100%,below:12pt)[\*Corresponding Author(s): #contacts.map(a=>[#nm(a), #mail(a.email)]).join("; ")]
    }
  }
  if "abstract" in slots {sec([Abstract]); slots.abstract}
  let kw=meta.at("keywords_list",default:())
  if kw.len()>0 {sec([Keywords]); kw.join(", ")}
  if "highlights" in slots {sec([Highlights]); slots.highlights}
  {
    show table:it=>[#metadata(it)#rawtable]
    slots.body
    if "appendix" in slots {sec([Appendix]);slots.appendix}
  }
  for (k,title) in (
    ("supporting_information",[Supporting Information]),("disclosures",[Disclosures]),
    ("competing_interests",[Conflict of Interest]),("funding_statement",[Funding Information]),
    ("preprint_statement",[Preprint Statement]),("data_availability",[Data Availability Statement]),
  ) {
    let value=get(k)
    if not blind and filled(value) {sec(title);value}
  }
  if not blind and "acknowledgements" in slots {sec([Acknowledgments]);slots.acknowledgements}
  if slots.bibliography not in (none,[],[ ]) {
    sec([References])
    {slots.at("bib_manual",default:none);if slots.bib_entries.len()>0{oni-bib-default(mode:"grid",entries:slots.bib_entries,leading:2pt,entry-spacing:6pt)}}
  }
  context {
    set par(leading:5pt,spacing:5pt,first-line-indent:0pt,justify:false)
    set figure.caption(position:top)
    set table(stroke:(_,y)=>(top:if y == 0 { .5pt },bottom:if y == 0 { .5pt }),inset:(x:4pt,y:3pt))
    show table:it=>block(breakable:true,stroke:(bottom:.5pt),it)
    for k in (image,table) {
      let sel=figure.where(kind:k)
      let xs=query(if k==table {sel.or(rawtable)} else {sel})
      if xs.len()>0 {
        sec(if k==image {[Figure titles and legends]} else {[Tables]})
        for f in xs {
          if f.func()==metadata {f.value}
          else {
            let n=actual(f)
            [#block(width:100%,sticky:true,above:9pt,below:5pt)[#link(f.location(),strong(fig-name(k,n))).#if f.caption!=none { [ #f.caption.body] }]#dest(k,n)]
            f.body
          }
        }
      }
    }
  }
}
