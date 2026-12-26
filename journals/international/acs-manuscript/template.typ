#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:), slots: (:))={
  let named=not meta.is_blind
  let authors=if named {meta.authors} else {()}
  let title=meta.title
  let dbl=meta.at("double_spacing",default:false)
  let corr=authors.filter(a=>a.at("corresponding",default:false))
  let c-mail=corr.filter(a=>a.at("email",default:"")!="")
  let affine(a)=a.affiliation_list.map(u=>if u.at("name_en",default:"")!=""{u.name_en}else{u.name}).filter(t=>t!="").dedup()
  let places=authors.map(affine).flatten().dedup()
  let cm=latin-serif.at(4)
  let lead=if dbl {12pt} else {4pt}
  let footer-offset=22pt
  set document(title: if title == "" {"Untitled manuscript"} else {title},author:authors.map(a=>a.name))
  set page(paper:"us-letter",margin:1in,footer-descent:footer-offset,
    footer:context align(center,text(font:cm,size:10pt,counter(page).display("1"))))
  set text(font:cm,size:10pt,lang:meta.lang_code,hyphenate:true,top-edge:.8em,bottom-edge:0pt)
  set par(leading:lead,spacing:lead,first-line-indent:15pt,justify:true)
  show regex("\\S{35,}"): t=>t.text.clusters().chunks(7).map(x=>x.join("")).join(sym.zws)
  set heading(numbering:if meta.at("number_sections",default:false) {"1.1"} else {none})
  show heading: set text(weight:"bold",size:14.4pt)
  show heading: set par(first-line-indent:0pt,justify:false)
  show heading: set block(above:18pt,below:10pt,sticky:true)
  show heading.where(level:2): set text(size:12pt)
  show heading.where(level:2): set block(above:14pt,below:7pt)
  show heading.where(level:3): set text(size:10pt)
  show heading.where(level:3): set block(above:10pt,below:5pt)
  show heading.where(level:4): set text(size:10pt,style:"italic")
  show heading.where(level:5).or(heading.where(level:6)).or(heading.where(level:7)).or(heading.where(level:8)).or(heading.where(level:9)): set text(size:10pt,style:"italic",weight:"regular")
  set math.equation(numbering:"(1)")
  show ref: it=>context {
    let e=it.element
    if e!=none and e.func()==math.equation {link(e.location(),numbering(e.numbering,..counter(math.equation).at(e.location())))}
    else if e!=none and e.func()==figure {
      let x=query(<acs-float-label>).find(v=>v.value.loc==e.location())
      if x!=none {link(e.location(),x.value.text)} else {it}
    } else {it}
  }
  set figure.caption(separator:[: ])
  show figure.where(kind:table): set figure.caption(position:top)
  show figure.where(kind:table):f=>{
   let t=if f.body.func()==table{f.body}else if f.body.func()==[].func(){f.body.children.find(x=>x.func()==table)}else{none}
   if f.placement!=none or (t!=none and t.children.len()<=1+t.columns.len()*3){f}else{
     block(width:100%,breakable:true,{
       if f.caption!=none{block(sticky:true,above:0pt,below:f.gap,f.caption)}
       show block:set block(breakable:true)
       f.body
     })
   }
 }
  show figure.caption: set text(size:10pt)
  show figure.caption: set par(first-line-indent:0pt,justify:false,leading:4pt)
  show figure.caption: it=>context {
    let prefix=if it.numbering==none {[]} else {[#it.supplement #it.counter.display(it.numbering): ]}
    let row=[#prefix#it.body]
    let one=measure(box(row)).width < 468pt
    align(if one {center} else {left},block(width:100%,sticky:it.kind==table,row))
  }
  set table(inset:(x:4pt,y:3pt),stroke:(_,y)=>(top:if y==0 {0.5pt}else{none},bottom:if y==0{.5pt}else{none}))
  show table: set text(size:9pt)
  show table: set par(first-line-indent:0pt,leading:4pt,spacing:3pt)
  show table: it=>context {
    let origin=here(); let c=counter("acs-table-notes")
    align(center,block(breakable:true,stroke:(bottom:.5pt),{
      show footnote: f=>context {c.step(); context {
        let n=numbering("a",c.get().first() - c.at(origin).first())
        [#super(emph(n))#metadata((table:origin,loc:f.location(),symbol:n,body:f.body)) <acs-table-note>]
      }}
      it
    }))
    for r in query(<acs-table-note>).filter(a=>a.value.table==origin) {align(center,text(size:9pt)[#super(emph(r.value.symbol))#h(.3em)#r.value.body])}
  }
  let bnum(loc)=context str(counter(footnote).at(loc).first() - query(selector(<acs-table-note>).before(loc)).len())
  show footnote: f=>context {
    let loc=f.location(); let target=query(<acs-body-note>).find(a=>a.value==loc)
    if target==none {super(bnum(loc))} else {link(target.location(),super(bnum(loc)))}
  }
  show footnote.entry: f=>context {
    let loc=f.note.location()
    if not query(<acs-table-note>).any(r=>r.value.loc==loc) {
      set text(size:8pt); set par(first-line-indent:0pt,leading:3pt)
      [#metadata(loc) <acs-body-note>#link(loc,super(bnum(loc)))#h(.45em)#f.note.body]
    }
  }
  show raw: set text(font:mono-stack,size:9pt)
  show raw.where(block:true): oni-raw-block
  {
    set par(first-line-indent:0pt,justify:false,leading:4.5pt,spacing:3pt)
    v(38pt)
    block(width:100%,sticky:authors.len()>0,align(center,{
      set par(leading:8.2pt)
      text(size:17.28pt,title)
    }))
    if named and authors.len()>0 {
      v(12pt)
      block(width:100%,align(center,text(size:12pt,authors.map(a=>{
        let ids=affine(a).map(v=>str(places.position(b=>b==v)+1)).join(",")
        [#a.name#if a in corr {super("*")}#if ids!="" {super(ids)}]
      }).join(", ",last:", and "))))
      if places.len()>0 {
        v(8pt)
        for (i,p) in places.enumerate() {
          block(width:100%,align(center,text(size:12pt)[#super(str(i+1))#p]))
        }
      }
      if c-mail.len()>0 {
        v(18pt)
        block(width:100%,align(center,text(size:12pt)[\*Email: #c-mail.map(a=>link("mailto:"+a.email,a.email)).join("; ")]))
      }
      if "author-note" in slots {block(width:100%,align(center,text(size:10pt,slots.at("author-note"))))}
    }
    if "abstract" in slots {
      v(16pt)
      pad(x:25pt,{
        set text(size:9pt)
        set par(first-line-indent:15pt,justify:true,leading:3.8pt,spacing:4pt)
        block(width:100%,sticky:true,align(center,strong([Abstract])))
        slots.abstract
      })
    }
  }
  if meta.keywords_list.len()>0 {heading[Keywords]; meta.keywords_list.join(", ")}
  if "abbreviations" in slots {heading[Abbreviations];slots.at("abbreviations")}
  slots.body
  for (key,label) in (("schemes",[Scheme]),("charts",[Chart]),("graphs",[Graph])) {
    if key in slots {
      let c=counter("acs-"+key)
      show figure.where(kind:image): it=>context {
        c.step()
        context {
          let name=[#label #c.display("1")]
          [#metadata((loc:it.location(),text:name)) <acs-float-label>]
          block(width:100%,breakable:false,align(center,[
            #it.body
            #if it.caption!=none {block(above:7pt,[#name: #it.caption.body])}
          ]))
        }
      }
      slots.at(key)
    }
  }
  if named and "acknowledgements" in slots {heading[Acknowledgements];slots.acknowledgements}
  if named and "funding" in slots {heading[Funding];slots.at("funding")}
  if "ai-declaration" in slots {heading[AI disclosure];slots.at("ai-declaration")}
  if "supplementary-information" in slots {heading[Supporting information];slots.at("supplementary-information")}
  if slots.bibliography!=none and slots.bibliography!=[] {
    heading[References]
    render-bib(slots.bibliography,size:10pt,leading:lead,entry-spacing:5pt)
  }
  if "appendix" in slots {heading[Appendix];slots.appendix}
  if "toc-graphic" in slots {
    pagebreak(weak:true)
    set text(font:latin-sans,size:10pt)
    show figure: it=>it.body
    set par(first-line-indent:0pt,leading:4pt,justify:false)
    let w=calc.clamp(meta.at("toc_width_in",default:3.25),0.3,6.4)*1in
    let h0=calc.clamp(meta.at("toc_height_in",default:1.75),0.3,8)*1in
    context {
      let m=block(width:w,breakable:false,slots.at("toc-graphic"))
      let h1=measure(m,width:w).height
      let k=if h1 <= h0 {100%} else {h0/h1*100%}
      let g=block(width:w,height:h0,align(center+horizon,scale(x:k,y:k,reflow:true,m)))
      if meta.at("toc_guides",default:false) {grid(columns:(.05in,w,.05in),rect(width:.05in,height:h0,fill:black),g,rect(width:.05in,height:h0,fill:black))}
      else {g}
    }
  }
}
