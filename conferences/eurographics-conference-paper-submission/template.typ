#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  let slots = if meta.is_blind {slots + ("ai-use": slots.at("ai-use-blind", default: none))} else {slots}
  show: oni-academic-defaults
  let g(k,d:"") = meta.at(k,default:d)
  let s(k) = slots.at(k,default:[])
  let has(x) = x not in (none, "", [], [ ])
  let authors = if meta.is_blind {()} else {meta.authors}
  let affiliations(a) = a.at("affiliation_list",default:()).map(u=>if u.at("name_en",default:"")!=""{u.name_en}else{u.name}).filter(u=>u!="").dedup()
  let units=authors.map(affiliations).flatten().dedup()
  let names = authors.map(a=>a.name)
  let contact(a) = a.at("email",default:"")
  set document(title:if has(meta.title){meta.title}else{"Untitled manuscript"},author:names)
  let sec(name,content) = {
    if has(content) {
      heading(level:1,numbering:none,name)
      content
    }
  }
  let bib(size:10pt,leading:2pt,hang:1.5em) = {
    if has(s("bibliography")){
      heading(level:1,numbering:none)[References]
      render-bib(s("bibliography"),size:size,leading:leading,entry-spacing:leading,hanging-indent:hang)
    }
  }
  let compact(content) = {
    set par(first-line-indent:0pt,leading:2pt,spacing:2pt)
    content
  }

  let run=g("submission_id")
  let venue=g("venue",d:"default")
  let eurovis=venue.starts-with("eurovis-")
  let full=venue in ("eurovis-full","eurovis-star")
  let final=g("publication_stage")=="final" and not meta.is_blind
  let year=g("event_year")
  let event=[Eurographics Conference on Visualization (EuroVis)#if year!=""{[ #year]}]
  let track=if venue=="eurovis-star"{[STAR – State of the Art Report]}else if venue=="eurovis-short"{[Short Paper]}else if venue=="eurovis-poster"{[Poster]}else{[]}
  let vol=[#if g("volume")!=""{[Volume #g("volume")]}#if g("issue")!=""{[  Number #g("issue")]}]
  let page-no()=[#counter(page).display("1") of #counter(page).final().first()]

  set page(paper:"a4",margin:(x:49pt,top:88pt,bottom:67pt),columns:2,
    header:context {
      if not eurovis{
        text(size:9pt,grid(columns:(1fr,1fr),align:(left,right),if run!=""{[Submission ID: #run]}else{[]},g("short_title",d:meta.title)))
      }else if counter(page).get().first()==1{
        set text(size:8pt)
        set par(first-line-indent:0pt,leading:2pt,spacing:2pt)
        grid(columns:(1fr,1fr),align:(left,right),[
          #event
          #if g("guest_editors")!=""{linebreak();g("guest_editors");if full{linebreak();[(Guest Editors)]}}
        ],[
          #if full and final{[COMPUTER GRAPHICS #emph[forum]];linebreak()}
          #if full{vol}
          #if track!=[]{linebreak();emph(track)}
        ])
      }else{
        set text(size:9pt)
        grid(columns:(44pt,1fr),align:(left,center),page-no(),[
          #if meta.is_blind{if run!=""{run}}else{names.join(", ")}
          #if (meta.is_blind and run!="") or names.len()>0{" / "}
          #g("short_title",d:meta.title)
        ])
      }
    },
    footer:context {
      if not eurovis{align(right,text(size:9pt,page-no()))}
      else{align(left,text(size:7pt,if final and g("copyright_line")!=""{g("copyright_line")}else if not final{[submitted to #event]}else{[]}))}
    })
  set columns(gutter:22.7pt)

  set text(font:latin-serif,size:9pt,lang:"en",top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:9pt,all:false),leading:2pt,spacing:3pt,justify:true)
  let runs(x) = {
    let prepared = oni-run-in-headings(x,levels:(3,))
    let parts = prepared.at("children",default:(prepared,))
    let i = 0
    while i < parts.len() {
      let p = parts.at(i)
      if p.func()==heading and p.at("depth",default:1)==3 {
        let end = i+1
        while end < parts.len() and parts.at(end).func() not in (parbreak,heading) {end+=1}
        v(12pt)
        {set par(first-line-indent:0pt);parts.slice(i,end).join()}
        i=end
      }else{p;i+=1}
    }
  }
  set heading(numbering:"1.1")
  show heading:set text(weight:"bold",size:9pt)
  show heading:set block(above:10pt,below:4pt,sticky:true)
  show heading.where(level:1).or(heading.where(level:2).or(heading.where(level:4).or(heading.where(level:5).or(heading.where(level:6).or(heading.where(level:7).or(heading.where(level:8).or(heading.where(level:9)))))))):set par(first-line-indent:0pt,leading:2pt,spacing:2pt)
  set figure(gap:6pt)
  set figure.caption(separator:[. ])
  show figure.where(kind:image):set figure(supplement:[Figure])
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.caption:set text(size:9pt)
  show figure.caption:set align(left)
  show figure.caption:set par(first-line-indent:0pt,leading:2pt,spacing:2pt)
  show figure.caption.where(position:top):set block(sticky:true)
  show figure.caption: cap=>context{
    if eurovis{
      let label=if cap.numbering==none{[]}else{strong[#cap.supplement #cap.counter.display(cap.numbering): ]}
      align(left,par(first-line-indent:0pt,justify:true,[#label#emph(cap.body)]))
    }else{cap}
  }
  set table(inset:(x:2pt,y:3pt))
  show table:set text(size:9pt)
  show table:set par(first-line-indent:0pt,leading:2pt,spacing:2pt)
  show footnote.entry:set text(size:8pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:2pt,spacing:2pt)
  set math.equation(numbering:"(1)",number-align:right)
  show heading.where(level:2):set text(weight:"bold")
  show heading.where(level:3):h=>context { strong[#if h.numbering!=none{numbering(h.numbering,..counter(heading).at(h.location()))} #h.body. ] }
  show heading.where(level:4).or(heading.where(level:5)).or(heading.where(level:6)):set text(weight:"regular",style:"italic")

  let front=block(width:100%,{
    set par(first-line-indent:0pt,leading:2pt,spacing:2pt)
    if eurovis{v(26pt)}
    if has(meta.title){block(width:100%,below:if eurovis{30pt}else{12pt},align(center,text(size:17.2pt,weight:"bold",meta.title)))}
    if meta.is_blind and run!=""{block(width:100%,below:12pt,align(center,[Submission ID: #run]))}
    if authors.len()>0{
      if eurovis{
        block(width:100%,below:8pt,align(center,authors.map(a=>[
          #a.name#if units.len()>1 and affiliations(a).len()>0{super(affiliations(a).map(u=>str(units.position(x=>x==u)+1)).join(","))}
        ]).join(", ")))
        for (i,u) in units.enumerate(){align(center,text(size:8pt,[#if units.len()>1{super(str(i+1))}#u]))}
      }else{
        block(width:100%,below:7pt,align(center,authors.map(a=>a.name).join(", ")))
        for u in units{align(center,text(size:9pt,u))}
      }
    }
    if has(s("abstract")) or has(s("ccs-concepts")){
      block(width:100%,inset:(x:24pt),above:if authors.len()>0 and units.len()>0{8pt}else{0pt},{
        line(length:100%,stroke:0.5pt)
        block(above:5pt,below:3pt,strong([Abstract]))
        text(style:"italic",s("abstract"))
        if has(s("ccs-concepts")){parbreak();[*CCS Concepts*];parbreak();s("ccs-concepts")}
        if meta.keywords_list.len()>0{parbreak();[*Keywords:* #meta.keywords_list.join(", ")]}
        v(6pt)
        line(length:100%,stroke:0.5pt)
      })
    }
  })
  context {
    if measure(front,width:497pt).height>480pt{set page(columns:1);front;set page(columns:2)}
    else{place(top,scope:"parent",float:true,clearance:9pt,front)}
  }
  runs(slots.body)
  if eurovis{
    let ack=if not meta.is_blind{s("acknowledgements")}else{[]}
    let ai=s("ai-use")
    if has(ack) or has(ai){
      heading(numbering:none)[Acknowledgements]
      if has(ack){ack}
      if has(ai){if has(ack){parbreak()};ai}
    }
  }else{
    if not meta.is_blind{sec([Acknowledgements],s("acknowledgements"))}
    if has(s("ai-use")){sec([AI Disclosure],s("ai-use"))}
  }
  if has(s("appendix")) {
    counter(heading).update(0)
    set heading(numbering:"A.1")
    show heading.where(level:1):set heading(supplement:[Appendix])
    runs(s("appendix"))
  }

  bib(size:9pt,leading:2pt)
}
