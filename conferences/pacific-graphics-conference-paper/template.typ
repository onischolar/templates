#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:),slots: (:)) = {
  show: oni-academic-defaults
  show: oni-figures.with(layout: parts=>{
    let cap=block(width:100%,sticky:parts.above,below:if parts.above{4pt}else{0pt},{
      set text(size:9pt)
      set par(first-line-indent:0pt,justify:true,leading:2pt,spacing:2pt)
      let contents=if parts.title in (none,[],[ ]){[]}else if parts.number==none{emph(parts.title)}else{[#strong(parts.number): #emph(parts.title)]}
      layout(size=>if measure(contents).width<=size.width{align(center,contents)}else{align(left,contents)})
      if parts.translated!=none{parbreak();emph(parts.translated)}
    })
    if parts.above{parts.words;if parts.title not in (none,[],[ ]){cap};parts.body}
    else{parts.body;if parts.title not in (none,[],[ ]){v(4pt);cap}}
    if parts.note!=none{block(above:3pt,parts.note)}
    parts.footnotes
  })
  let s(k)=slots.at(k,default:none)
  let m(k)=meta.at(k,default:"")
  let has(x)=x not in (none,"",[],[ ])
  let blind=meta.is_blind
  let separate=m("document_part")=="supplement"
  let people=if blind{()}else{meta.authors}
  let units(a)=a.at("affiliation_list",default:()).map(u=>if has(u.at("name_en",default:"")){u.name_en}else{u.name}).filter(has).dedup()
  let orgs=people.map(units).flatten().dedup()
  let event="Pacific Graphics"+if has(m("conference_year")){" "+m("conference_year")}else{""}
  let track=if m("track")=="journal"{"Journal paper"}else if m("track")=="poster"{"Poster"}else if m("track")=="demo"{"Demo"}else{"Conference paper"}
  let title-short=if has(m("short_title")){m("short_title")}else{
    let words=meta.title.split(" ")
    words.fold("",(out,w)=>if (out+" "+w).len()<=52{if out==""{w}else{out+" "+w}}else{out})
  }
  let lead-name=if people.len()>0{people.first().name+if people.len()>1{" et al."}else{""}}else{m("submission_id")}
  set document(title:meta.title,author:people.map(a=>a.name))
  set page(paper:"a4",margin:(x:49pt,top:88pt,bottom:110pt),columns:2,numbering:none,
    header:context{
      let n=counter(page).get().first()
      let number=[#n of #counter(page).final().first()]
      set text(size:9pt)
      if n==1{
        set text(size:8pt)
        grid(columns:(1fr,1fr),align:(left,right),[
          #event
          #if has(m("editors")){linebreak();m("editors");linebreak();[(Guest Editors)]}
        ],if m("track")=="journal"{m("volume_issue")}else{track})
      }else{
        let running=[#lead-name#if has(lead-name) and has(title-short){[ #text("/") ]}#title-short]
        if calc.odd(n){grid(columns:(1fr,auto),align:(center,right),running,number)}
        else{grid(columns:(auto,1fr),align:(left,center),number,running)}
      }
    },
    footer:if blind{align(right,text(size:6pt,style:"italic",[submitted to #event]))}else{none})
  set columns(gutter:8mm)
  set text(font:("Times New Roman",)+latin-serif,size:9pt,lang:"en",top-edge:1em,bottom-edge:0pt)
  set par(justify:true,first-line-indent:(amount:1em,all:false),leading:2pt,spacing:2pt)
  let runs(x) = {
    let prepared = oni-run-in-headings(x,levels:(3,))
    let parts = prepared.at("children",default:(prepared,))
    let i = 0
    while i < parts.len() {
      let p = parts.at(i)
      if p.func()==heading and p.at("depth",default:1)==3 {
        let end = i+1
        while end < parts.len() and parts.at(end).func() not in (parbreak,heading) {end+=1}
        v(11pt)
        {set par(first-line-indent:0pt);parts.slice(i,end).join()}
        i=end
      }else{p;i+=1}
    }
  }
  set heading(numbering:"1.1.")
  show heading:set text(size:9pt,weight:"bold")
  show heading.where(level:1).or(heading.where(level:2).or(heading.where(level:4).or(heading.where(level:5).or(heading.where(level:6).or(heading.where(level:7).or(heading.where(level:8).or(heading.where(level:9)))))))):set par(first-line-indent:0pt,justify:false,leading:2pt,spacing:2pt)
  show heading:set block(width:100%,above:10pt,below:8pt,sticky:true)
  show heading.where(level:3):h=>context { strong[#if h.numbering!=none{numbering(h.numbering,..counter(heading).at(h.location()))} #h.body. ] }
  show heading.where(level:4):set text(size:9pt,style:"italic",weight:"regular")
  set figure(gap:4pt)
  show figure:set block(above:6pt,below:6pt)
  show figure.where(kind:image):set figure(supplement:[Figure],numbering:"1")
  show figure.where(kind:table):set figure(supplement:[Table],numbering:"1")
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.caption:set text(size:9pt,style:"italic")
  set figure.caption(separator:[: ])
  show figure.caption:set par(first-line-indent:0pt,justify:true,leading:2pt,spacing:2pt)
  show figure.caption:set block(width:100%)
  show figure.caption.where(position:top):set block(sticky:true)
  set table(inset:3pt,align:left+top)
  show table:set text(size:9pt)
  show table.cell:set par(first-line-indent:0pt,leading:2pt,spacing:2pt)
  set math.equation(numbering:"(1)",number-align:right)
  // EG prohibits footnotes. Preserve explanatory content as a parenthetical note.
  set footnote.entry(separator:none,gap:0pt,clearance:0pt,indent:0pt)
  show footnote.entry: _=>none
  show footnote: it=>[(#it.body)]
  let centered(value,size:9pt,weight:"regular",gap:4pt)=if has(value){
    block(width:100%,below:gap,sticky:true,align(center,text(size:size,weight:weight,value)))
  }
  let front=block(width:100%,{
    set par(first-line-indent:0pt,justify:false,leading:2pt,spacing:2pt)
    centered(meta.title,size:17pt,weight:"bold",gap:20pt)
    if blind and has(m("submission_id")){centered([Submission ID: #m("submission_id")],gap:18pt)}
    if people.len()>0{
      centered(people.map(a=>[#a.name#if orgs.len()>1 and units(a).len()>0{super(units(a).map(u=>str(orgs.position(v=>v==u)+1)).join(","))}]).join([, ]),gap:8pt)
      for (i,u) in orgs.enumerate(){centered([#if orgs.len()>1{super(str(i+1))}#u],gap:3pt)}
    }
    if has(s("abstract")) or has(s("ccs-concepts")) or meta.keywords_list.len()>0{
      block(width:100%,inset:(x:22pt),above:18pt,{
        set par(first-line-indent:0pt,justify:true,leading:2pt,spacing:2pt)
        line(length:100%,stroke:.5pt)
        if has(s("abstract")){block(above:5pt,below:3pt,sticky:true,strong[Abstract]);emph(s("abstract"))}
        if has(s("ccs-concepts")){v(9pt);strong[CCS Concepts];parbreak();s("ccs-concepts")}
        if meta.keywords_list.len()>0{v(5pt);[#strong[Keywords:] #meta.keywords_list.join(", ")]}
        v(5pt)
        line(length:100%,stroke:.5pt)
      })
    }
  })
  if separate{
    heading(numbering:none,outlined:false,level:1,align(center,text(size:14pt,weight:"bold",[Supplementary material])))
    centered(meta.title,size:12pt,weight:"bold",gap:8pt)
    if has(s("supplement")){
      set heading(numbering:none)
      runs(s("supplement"))
    }
  }else{
  place(top,scope:"parent",float:true,clearance:10pt,front)
  if has(s("body")){runs(s("body"))}

  if not blind and has(s("acknowledgements")){
    heading(numbering:none)[Acknowledgements]
    s("acknowledgements")
  }
  if has(s("appendix")){
    let contents=s("appendix")
    let pieces=contents.fields().at("children",default:(contents,))
    let cuts=range(pieces.len()).filter(i=>pieces.at(i).func()==heading and pieces.at(i).at("depth",default:1)==1)
    let count=calc.max(1,cuts.len())
    counter(heading).update(0)
    for i in range(count){
      let letter=numbering("A",i+1)
      counter(figure.where(kind:image)).update(0)
      counter(figure.where(kind:table)).update(0)
      counter(math.equation).update(0)
      {
        set heading(numbering:(..ns)=>{
          let n=ns.pos()
          if n.len()==1{[Appendix #letter]}else{numbering("A.1",i+1,..n.slice(1))}
        },supplement:[Appendix])
        set figure(numbering:n=>[#letter#n])
        show figure.where(kind:table):set figure(numbering:n=>[#letter#n])
        show figure.where(kind:image):set figure(numbering:n=>[#letter#n])
        set math.equation(numbering:n=>[(#letter#n)])
        if cuts.len()==0{heading(numbering:none)[Appendix A]}
        let from=if i==0{0}else{cuts.at(i)}
        let to=if cuts.len()>0{cuts.at(i+1,default:pieces.len())}else{pieces.len()}
        runs(pieces.slice(from,to).join())
      }
    }
  }
  if has(s("supplement")){block(width:100%,above:5pt,below:5pt,[Supplementary material is supplied separately.])}
  }
  let bibliography=s("bibliography")
  let manual=s("bib_manual")
  if has(bibliography) or has(manual){
    heading(numbering:none)[References]
    if has(bibliography){render-bib(bibliography,size:9pt,leading:2pt,entry-spacing:2pt)}
    else{render-bib(manual,size:9pt,leading:2pt,entry-spacing:2pt)}
  }
}
