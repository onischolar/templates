#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:))={
  let dbl=true
  let named=not meta.is_blind
  let authors=if named {meta.authors} else {()}
  let size=if dbl {9pt} else {10pt}; let pitch=if dbl {11.5pt} else {12.5pt}
  let bodywidth=178mm
  let art=meta.at("article_type",default:""); let subart=meta.at("article_subtype",default:"")
  let journal=meta.at("journal_title",default:"")
  let year=meta.at("publication_year",default:""); let volume=meta.at("volume",default:"")
  let doi=if named {meta.at("doi",default:"")} else {""}
  let legal=if named {slots.at("copyright",default:[])} else {[]}
  let subtitle=meta.at("subtitle",default:"")
  let history=if named {(
    ("Received",meta.at("received",default:"")),
    ("Revised",meta.at("revised",default:"")),
    ("Accepted",meta.at("accepted",default:"")),
  ).filter(x=>x.last()!="").map(((l,v))=>[*#l:* #v])} else {()}
  let sep=[#h(.28em)|#h(.28em)]
  let field(lbl,v)={ if v!=none and v!=[] and v!="" {block([*#lbl:* #v])} }
  let fields(lbl,k,who: true)={ if who and k in slots {field(lbl,slots.at(k))} }
  let tidy(a)=a.affiliation_list.map(u=>if u.at("name_en",default:"")!=""{u.name_en}else{u.name}).filter(t=>t!="").dedup()
  let affs=authors.map(tidy).flatten().dedup()
  let gray=rgb("#e6e6e6"); let rule=rgb("#a6a6a6")
  set document(title:if meta.title==""{ "Untitled manuscript" }else{ meta.title },author:authors.map(a=>a.name))
  set text(font:latin-serif,size:size,lang:meta.lang_code,hyphenate:true,top-edge:.8em,bottom-edge:0pt)
  set par(leading:pitch - 0.8 * size,spacing:pitch - 0.8 * size,justify:true,first-line-indent:1em)
  show regex("\\S{34,}"): token=>token.text.clusters().chunks(7).map(cs=>cs.join("")).join(sym.zws)
  set list(spacing:2pt); set enum(spacing:2pt)
  set columns(gutter:6mm)
  set page(width:210mm,height:276mm,margin:(x:16mm,top:12mm,bottom:30mm),columns:if dbl {2} else {1},
    foreground:context {
      if counter(page).get().first()==1 {
        set text(size:7pt)
        set par(justify:false,first-line-indent:0pt,leading:3pt)
        let lic=text(size:6.2pt,legal)
        if legal!=[] and measure(lic,width:bodywidth).height < 20pt {
          place(top+left,dx:16mm,dy:715pt,block(width:bodywidth,lic))
        }
        place(top+left,dx:16mm,dy:750pt,line(length:bodywidth,stroke:.35pt+rule))
        place(top+left,dx:16mm,dy:753pt,[#emph(journal)#if journal!="" and year!="" {[, ]}#year#if volume!="" {[; v#volume]}])
        if doi!="" {place(top+left,dx:16mm,dy:763pt,link("https://doi.org/"+doi))}
      }
    },
    footer-descent:24.25mm,footer:context {
      set text(size:7pt)
      let n=counter(page).get().first()
      let count=[#n of #counter(page).final().first()]
      let label=[#emph(journal)#if journal!="" and year!="" {[, ]}#year]
      if n==1 {align(right,count)}
      else {grid(columns:(1fr,1fr),align:(left,right),if calc.odd(n) {label} else {count},if calc.odd(n) {count} else {label})}
    })
  let sectionmark=[#h(5pt)#box(width:.5pt,height:8.5pt,baseline:1.8pt,fill:black)#h(5pt)]
  set heading(numbering:(..n)=>[ #numbering("1.1",..n.pos())#sectionmark])
  show link: set text(fill:rgb("#0000ff"))
  show heading.where(level: 1): set par(first-line-indent:0pt,justify:false)
  show heading.where(level: 2): set par(first-line-indent:0pt,justify:false)
  show heading.where(level: 3): set par(first-line-indent:0pt,justify:false)
  show heading: set text(weight:"bold",size:if dbl {10pt} else {11pt})
  show heading.where(level: 1): set block(above:27pt,below:8pt,sticky:true)
  show heading.where(level: 2): set block(above:27pt,below:8pt,sticky:true)
  show heading.where(level: 3): set block(above:27pt,below:8pt,sticky:true)
  show heading.where(level:2): set block(above:23pt,below:8pt)
  show heading.where(level:3): set block(above:20pt,below:8pt)
  show heading.where(level:3).or(heading.where(level:4)).or(heading.where(level:5)).or(heading.where(level:6)).or(heading.where(level:7)).or(heading.where(level:8)).or(heading.where(level:9)): set text(size:size)
  let inline-head(it)=context [
    #if it.numbering!=none {numbering(it.numbering,..counter(heading).at(it.location()))}
    #it.body#h(0.8em)
  ]
  show heading.where(level:4): inline-head
  show heading.where(level:5): inline-head
  set math.equation(numbering:"(1)")
  show ref: it=>context {
    let e=it.element
    if e!=none and e.func()==math.equation {link(e.location(),numbering(e.numbering,..counter(math.equation).at(e.location())))} else {it}
  }
  set figure.caption(separator:sep)
  show figure.where(kind:table): set figure.caption(position:top)
  show figure.caption: set par(first-line-indent:0pt,justify:false,leading:3.6pt)
  show figure.caption: set text(size:8pt)
  show figure.caption: it=>context {
    let lead=if it.numbering==none {[]} else {
      [#text(tracking:1pt,weight:"bold",upper(it.supplement)) #strong(it.counter.display(it.numbering))#sep]
    }
    align(left,block(sticky:it.kind == table,width:100%,above:3pt,below:4pt,[#lead #it.body]))
  }
  set table(inset:(x:4pt,y:3pt),stroke:(_,y)=>(top:if y==0 {.5pt}else if y>1 {.25pt+luma(205)}else{none},bottom:if y==0{.5pt}else{none}))
  let marks=meta.at("table_note_markers",default:"").clusters()
  let wiley-table(it,floating:false)=context {
    let start=here(); let initial=counter(footnote).at(start).first(); let b=counter("wiley-table-notes")
    block(breakable:true,stroke:(bottom:.5pt),{
      set footnote(numbering:if floating{n=>{let k=calc.max(1,n - initial);marks.at(k - 1,default:numbering("a",k))}}else{"1"})
      show footnote: f=>context { b.step(); context {
        let n=b.get().first() - b.at(start).first(); let m=marks.at(n - 1,default:numbering("a",n))
        [#super(m)#metadata((table:start, loc:f.location(), symbol:m, body:f.body)) <wiley-table-note>]
      }}
      it
    })
    if not floating{for hit in query(<wiley-table-note>).filter(q=>q.value.table==start) {align(left,text(size:if dbl {7pt} else {8pt})[#super(hit.value.symbol)#h(.3em)#hit.value.body])}}
  }
  show figure.where(kind:table):f=>{show table:t=>wiley-table(t,floating:f.scope=="parent" and f.placement!=none);f}
  show table: set text(size:if dbl {8.5pt} else {9.5pt})
  show table: set par(first-line-indent:0pt,leading:3pt)
  let bnum(loc)=context str(counter(footnote).at(loc).first() - query(selector(<wiley-table-note>).before(loc)).len())
  show footnote: f=>context {let loc=f.location(); let a=query(<wiley-note>).find(k=>k.value==loc); if a==none {super(bnum(loc))} else {link(a.location(),super(bnum(loc)))}}
  show footnote.entry: f=>context {
    let loc=f.note.location()
    if not query(<wiley-table-note>).any(q=>q.value.loc==loc) {text(size:if dbl {7pt} else {8pt})[#metadata(loc) <wiley-note>#link(loc,super(bnum(loc)))#h(.45em)#f.note.body]}
  }
  show raw: set text(font:mono-stack,size:8pt); show raw.where(block:true): oni-raw-block
  let front={
    set par(justify:false,first-line-indent:0pt,leading:4pt,spacing:4pt)
    grid(columns:(1fr,26.5mm),gutter:4mm,align:(left,right),
      text(size:10pt,style:"italic",weight:"bold",journal),image("Wiley-publisher-mark.png",width:26.5mm,alt:"Wiley"))
    if journal!="" {line(length:100%,stroke:.35pt+rule)}
    if art!="" {
      v(21mm)
      block([#box(width:4pt,height:15pt,baseline:4pt,fill:black)#h(7.5pt)#text(weight:"bold",tracking:1pt,size:10pt,upper(art))#if named and meta.at("open_access",default:false) {
        h(6pt); box(baseline:2pt,image("wiley-open-access.png",width:50.4pt,alt:"Open Access"))
      }])
    }
    if subart!="" {block(text(size:8pt,style:"italic",subart))}
    if art!="" or subart!="" { v(8.6mm) }
    block(sticky:authors.len()>0,text(weight:"bold",size:if dbl {18pt} else {19pt},meta.title))
    if subtitle!="" {block(text(size:if dbl {16pt} else {17pt},weight:"bold",subtitle))}
    if named and authors.len()>0 {
      v(8pt)
      block(text(size:size,authors.map(a=>{
        let ids=tidy(a).map(t=>str(affs.position(q=>q==t)+1)).join(",")
        let orcid=a.at("orcid",default:"")
        [#a.name#if ids!="" {super(ids)}#if orcid!="" {
          h(2pt)
          link("https://orcid.org/"+orcid,text(fill:rgb("#598518"),weight:"bold",size:7pt,[iD]))
        }]
      }).join(sep)))
      v(8pt)
      set text(size:if dbl {7.5pt} else {8.5pt})
      set par(leading:4pt,spacing:4pt,first-line-indent:0pt,justify:false)
      if affs.len()>0 {block(affs.enumerate().map(((i,a))=>[#super(str(i+1))#a]).join(sep))}
      let corr=authors.filter(a=>a.at("corresponding",default:false))
      if corr.len()>0 {field("Correspondence",corr.map(a=>{
        let e=a.at("email",default:"")
        [#a.name#if e!="" {[(#link("mailto:"+e,e))]}]
      }).join(sep))}
      fields("Present address","present-address"); fields("Equal contribution","equal-contribution")
      fields("Author note","author-note")
    }
    set text(size:if dbl {7.5pt} else {8.5pt})
    if history.len()>0 {block(history.join(sep))}
    fields("Editor","editor",who:named); fields("Funding","funding",who:named)
    if "dedication" in slots and named {block(emph(slots.at("dedication")))}
    if meta.keywords_list.len()>0 {field("Keywords",meta.keywords_list.join(" | "))}
    let legacy = meta.at("classification_codes",default:(:))
    for (tag,v) in legacy {
      if tag not in ("MSC","PACS","JEL") {field(tag,v)}
    }
    for k in ("MSC","PACS","JEL") {
      let custom = meta.at(lower(k)+"_codes",default:"")
      let v = if custom!="" {custom} else {legacy.at(k,default:"")}
      if v != "" {field(k,v)}
    }
    if "abstract" in slots {
      block(width:100%,breakable:true,fill:gray,inset:3.5mm,{
        set par(leading:13pt - 0.8 * size,first-line-indent:0pt,justify:true)
        block(sticky:true,text(size:if dbl {10pt} else {11pt},weight:"bold",[ABSTRACT]))
        text(size:size,slots.abstract)
      })
    }
    fields("Abbreviations","abbreviations")
  }
  context {
    if not dbl {front}
    else if measure(front,width:bodywidth).height>175mm {set page(columns:1); front}
    else {place(top+left,scope:"parent",float:true,clearance:10pt,block(width:100%,front))}
  }
  if legal!=[] {
    context {
      let t=text(size:6.2pt,legal)
      if measure(t,width:bodywidth).height >= 20pt {
        block(breakable:true,t)
      }
    }
  }
  let parts(d)=if d.func() == [].func() {d.children} else {(d,)}
  oni-run-in-headings(slots.body)
  for (lbl,k,allowed) in (
    ([Author Contributions],"credit",named),
    ([Acknowledgments],"acknowledgements",named),
    ([Conflicts of Interest],"competing-interests",true),
    ([Ethics Statement],"ethics",true),
    ([Data Availability Statement],"data-availability",true),
    ([Consent],"consent",true),
    ([AI Use Disclosure],"ai-declaration",true),
  ) {
    if allowed and k in slots {heading(numbering:none,lbl); slots.at(k)}
  }
  if slots.bibliography!=none and slots.bibliography!=[] {
    heading(numbering:none)[References]; render-bib(slots.bibliography,size:if dbl {8.5pt} else {9pt},leading:3pt,entry-spacing:2pt)
  }
  if "supporting-information" in slots {heading(numbering:none)[Supporting Information]; slots.at("supporting-information")}
  if "appendix" in slots {
    heading(numbering:none)[APPENDIX]
    let d=oni-run-in-headings(slots.appendix); let a=0; counter(heading).update(0); counter(figure.where(kind:image)).update(0)
    counter(figure.where(kind:table)).update(0); counter(math.equation).update(0)
    set heading(numbering:(..n)=>[ #numbering("A.1",..n.pos()) #h(.4em)])
    for p in parts(d) {
      if p.func()==heading and p.depth==1 {
        a += 1
        p
      } else {
        let n=calc.max(a,1)
        set figure(numbering:i=>numbering("A1",n,i))
        set math.equation(numbering:i=>[(#numbering("A1",n,i))])
        p
      }
    }
  }
}
