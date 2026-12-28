#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults
  let mode=meta.at("output_part",default:"manuscript")
  let people=if meta.is_blind or mode not in ("manuscript","accepted","proposal","accepted_supplement"){()}else{meta.authors}
  set document(title:if meta.title==""{"Untitled manuscript"}else{meta.title},author:people.map(a=>a.name))
  set page(paper:"us-letter",margin:1in,header:none,numbering:if mode=="title"{none}else{"1"},number-align:bottom+center)
  set text(font:latin-serif,lang:"en",size:12pt,top-edge:1em,bottom-edge:0pt)
  set par(leading:8.7pt,spacing:8.7pt,first-line-indent:(amount:10.1pt,all:true),justify:true)
  let sn(..n)={
    let x=n.pos()
    if x.len()==1{numbering("I.",x.at(0,default:1))}
    else if x.len()==2{numbering("A.",x.at(-1,default:1))}
    else{[]}
  }
  set heading(numbering:sn)
  show heading:h=>context {
    let n=counter(heading).at(h.location())
    set par(first-line-indent:0pt)
    if h.depth<=2{
      let lab=if h.numbering!=none and n.len()>0{[#numbering(h.numbering,..n) #h.body]}else{h.body}
      block(width:100%,above:13pt,below:13pt,sticky:true,align(center,
        if h.depth==2{text(style:"italic",lab)}else{strong(lab)}
      ))
    }else if h.depth==3{text(style:"italic",h.body);[.—]}else{strong(h.body);[: ]}
  }
  set math.equation(numbering:"(1)",number-align:start)
  show footnote.entry:set text(size:8pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:1pt)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.caption:c=>context{
    set par(first-line-indent:0pt,leading:2pt)
    let lab=if c.numbering==none{[]}else{smallcaps([#c.supplement #c.counter.display(c.numbering)])}
    block(sticky:c.kind == table,width:100%,align(center,text(size:8pt,[#lab#if lab!=[]{if c.kind==table{[—]}else{[. ]}}#smallcaps(c.body)])))
  }
  set table(stroke:(_,y)=>(top:if y==0{.5pt},bottom:if y==0{.5pt}),inset:(x:3pt,y:3pt))
  show table:set text(size:12pt)
  show table:t=>block(breakable:true,stroke:(bottom:.5pt),t)
  show raw.where(block:true):oni-raw-block
  show link:l=>{show regex("\\S{32,}"):p=>p.text.clusters().chunks(8).map(c=>c.join()).join(sym.zws);l}
  let title_sheet=false
  let supplemental=mode in ("supplement","accepted_supplement")

  {
    set par(first-line-indent:0pt,leading:8.7pt)
    align(center,text(if supplemental{[Supplemental Appendix to “#meta.title”]}else{meta.title},font:latin-sans,size:14pt))
    if people.len()>0 and supplemental {
      align(center,people.map(a=>a.name).join(", ",last:if people.len()==2{" and "}else{", and "}))
    }
    if not meta.is_blind and not supplemental{
      let author-line=people.map(a=>a.name).join(", ",last:if people.len()==2{" and "}else{", and "})
      let contacts=people.map(a=>{
        let u=a.at("affiliation_list",default:()).map(u=>if u.at("name_en",default:"")!=""{u.name_en}else{u.at("name",default:"")}).filter(x=>x!="").dedup().join("; ")
        let e=a.at("email",default:"")
        if u not in ("",none) or e!=""{[#a.name#if u not in ("",none){[: #u]}#if e!=""{[ (#e)]}]}else{[]}
      }).filter(x=>x!=[]).join("; ")
      let note=(if title_sheet{[]}else{contacts},slots.at("author-note",default:none),slots.at("acknowledgements",default:none),slots.at("funding",default:none),slots.at("author-contributions",default:none),slots.at("ethics",default:none),slots.at("trial-registration",default:none)).filter(x=>x!=none and x!=[]).join(parbreak())
      if people.len()>0 or note not in (none,[],[ ]){
        v(8pt)
        align(center,[#if people.len()>0{[By #smallcaps(author-line)]}#if note not in (none,[],[ ]){footnote(note,numbering:"*");counter(footnote).update(0)}])
      }
      if title_sheet and contacts!=[]{v(12pt);contacts}
    }
    if not title_sheet and not supplemental and "abstract" in slots{
      block(width:100%,inset:(x:33.1pt),above:8pt,below:30pt,{
        set text(style:"italic")
        slots.abstract
      })
    }
  }
  if mode=="proposal" {slots.at("body",default:[]);slots.at("appendix",default:[]);if slots.at("supplement",default:none) not in (none,[],[ ]){block(text(style:"italic",[Supplemental material: select Separate supplemental appendix to export it.]))};if slots.bibliography not in (none,[]){heading(numbering:none)[References];render-bib(slots.bibliography,size:12pt,leading:8.7pt,entry-spacing:8.7pt)};return}
  if supplemental {
    let standalone=meta.at("supplement_source",default:"slot")=="standalone_body"
    let supplemental-content=if standalone{slots.at("body",default:none)}else{slots.at("supplement",default:none)}
    if supplemental-content in (none,[],[ ]) {return}
    counter(figure.where(kind:image)).update(0)
    counter(figure.where(kind:table)).update(0)
    counter(math.equation).update(0)
    set figure(numbering:"S1")
    set math.equation(numbering:"(S1)")
    supplemental-content
    if slots.bibliography not in (none,[]){
      block(width:100%,above:13pt,below:13pt,sticky:true,align(center,smallcaps[References]))
      render-bib(slots.bibliography,size:12pt,leading:8.7pt,entry-spacing:8.7pt)
    }
    return
  }
  let nodes(x)=if x.has("children"){x.children}else{(x,)}
  let write-flow(items)={
    show heading.where(level:3):set heading(numbering:none)
    show heading.where(level:4):set heading(numbering:none)
    show heading.where(level:5):set heading(numbering:none)
    show heading.where(level:6):set heading(numbering:none)
    show heading.where(level:3):h=>[#text(style:"italic",h.body).—]
    show heading.where(level:4):h=>[#strong(h.body): ]
    show heading.where(level:5):h=>[#strong(h.body): ]
    show heading.where(level:6):h=>[#strong(h.body): ]
    if items.len()>0{oni-run-in-headings(items.join(),levels:(3,4,5,6))}
  }
  let h1(x)=x.func()==heading and x.depth==1
  let body=nodes(slots.body)
  let start=body.position(x=>h1(x))
  if start!=none and lower(body.at(start).body.at("text",default:""))=="introduction"{
    body.slice(0,start).join()
    {set heading(numbering:none,outlined:false);show heading:_=>[];body.at(start)}
    let rest=body.slice(start+1)
    let boundary=rest.enumerate().find(((i,x))=>x.func()==parbreak and rest.slice(0,i).any(y=>y.has("text") and y.text.match(regex("\\S"))!=none))
    let first=if boundary==none{none}else{boundary.at(0,default:none)}
    if first!=none {
      {set par(first-line-indent:0pt);write-flow(rest.slice(0,first))}
      write-flow(rest.slice(first))
    }else{set par(first-line-indent:0pt);write-flow(rest)}
  }else{write-flow(body)}
  if slots.at("appendix",default:none) not in (none,[]) {
    pagebreak(weak:true)
    let index=0
    let body=nodes(slots.appendix)
    let chapter=counter("aer-appendix")
    counter(heading).update(0)
    set heading(supplement:[Appendix],numbering:(..ns)=>{
      let x=ns.pos()
      if x.len()==1{numbering("A",x.first())}
      else{sn(..x)}
    })
    show heading.where(level:1):set heading(numbering:"A")
    show heading.where(level:2):set heading(supplement:[Section])
    show heading.where(level:1): h=>context {
      let k=chapter.get().at(0,default:1)
      let prefix=[Appendix #numbering("A",k)]
      block(width:100%,sticky:true,above:13pt,below:13pt,align(center,strong([#prefix#if h.body!=[] and h.body!=[Appendix]{[. #h.body]}])))
    }
    let appno(..ns)=numbering("A",chapter.get().at(0,default:1))+str(ns.pos().at(0,default:1))
    set figure(numbering:appno)
    set math.equation(numbering:(..ns)=>[\(#appno(..ns)\)])
    if not body.any(h1) {
      chapter.update(1)
      counter(figure.where(kind:table)).update(0)
      counter(figure.where(kind:image)).update(0)
      counter(math.equation).update(0)
      heading(level:1)[Appendix]
    }
    for x in body {
      if h1(x){
        index+=1
        chapter.update(index)
        counter(figure.where(kind:table)).update(0)
        counter(figure.where(kind:image)).update(0)
        counter(math.equation).update(0)
      }
      x
    }
  }
  if slots.bibliography not in (none,[]){
    block(width:100%,above:13pt,below:13pt,sticky:true,align(center,smallcaps[References]))
    render-bib(slots.bibliography,size:12pt,leading:8.7pt,entry-spacing:8.7pt)
  }

  // Non-empty sections left out of a submission variant must remain findable.
  let omitted-slot(k)=slots.at(k,default:none) not in (none,"",[],[ ])
  let omission-notice(c)=block(width:100%,above:6pt,below:6pt,text(size:.85em,style:"italic",c))
  if mode in ("manuscript","accepted") {
    if omitted-slot("supplement") {
      omission-notice(if mode=="accepted" { "Supplementary material is not included in this main export. Select Accepted supplemental appendix to view or export it." } else { "Supplementary material is not included in this main export. Select Separate supplemental appendix to view or export it." })
    }
  }
}
