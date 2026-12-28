
#import "/__oni__/prelude.typ": latin-serif
#import "/__oni__/bib.typ": oni-bib-default
#let oni-template(meta:(:),slots:(:))={
  show figure.where(kind: image): it => context {
    let step = 13pt
    if it.placement == none {
      block(above: step, below: step, it)
    } else {
      set place(clearance: calc.max(step.to-absolute(), place.clearance.to-absolute()))
      it
    }
  }
  let get(k,d:"")=meta.at(k,default:d)
  let has(x)=x not in (none,"",(),[])
  let selected-file=get("document_part",d:"main")
  let part=selected-file
  let blind=meta.is_blind
  let au=if blind{()}else{get("authors",d:())}
  let names=au.map(a=>if has(a.at("name_en",default:"")){a.name_en}else{a.name})
  let units(a)=a.at("affiliation_list",default:()).filter(u=>has(u.name)).dedup(key:u=>u.name)
  let all=au.map(units).flatten().dedup(key:u=>u.name)
  let unit(u)=if has(u.at("name_en",default:"")){u.name_en}else{u.name}
  let abs=slots.at("abstract",default:none)
  let keys=get("keywords_list",d:())
  let short=get("subtitle")
  let title()={
    set par(first-line-indent:0pt,leading:2pt,spacing:2pt,justify:false)
    block(width:100%,below:4pt,sticky:true,text(size:15pt,top-edge:15pt,weight:"bold",meta.title))
    if has(short){block(width:100%,below:6pt,sticky:true,text(size:13pt,top-edge:13pt,style:"italic",short))}
  }
  let band(s)=block(width:100%,above:26pt,below:13pt,sticky:true,text(size:13pt,top-edge:13pt,weight:"bold",upper(s)))
  let emit(s,x)={if has(x){band(s);x;parbreak()}}
  let folio()=context{
    let n=counter(page).get().first()
    set text(size:11pt)
    align(if calc.even(n){left}else{right},pad(right:if calc.even(n){0pt}else{7pt},str(n)))
  }
  set document(title:meta.title,author:names)
  set text(font:latin-serif,size:11pt,top-edge:11pt,bottom-edge:0pt,lang:"en",region:"GB")
  set par(leading:2pt,spacing:2pt,first-line-indent:(amount:15pt,all:true),justify:true)
  set page(paper:"a4",margin:(top:23mm,bottom:25mm,left:20mm,right:70mm),header:none,footer:none)
  let title-page=not blind and au.len()>0
  if title-page or part=="title"{
    v(60.9pt)
    title()
    v(24pt)
    {
      set par(first-line-indent:0pt,justify:false)
      for (i,a) in au.enumerate(){
        if i>0{[, ]}
        names.at(i)
        let ii=units(a).map(u=>str(1+all.position(v=>v.name==u.name)))
        if ii.len()>0{super(ii.join(","))}
        if a.at("corresponding",default:false){super("*")}
        let id=a.at("orcid",default:"")
        if has(id){[ #link("https://orcid.org/"+id,id)]}
      }
      parbreak()
      for (i,u) in all.enumerate(){
        set text(size:9pt,top-edge:9pt,style:"italic")
        [#(i+1) #unit(u)]
        parbreak()
      }
      for a in au.filter(a=>a.at("corresponding",default:false)){
        let em=a.at("email",default:"")
        if has(em){
          text(size:9pt,top-edge:9pt,style:"italic",[\* Corresponding Author, Email: #link("mailto:"+em,em.replace(regex("[@._/+:-]"),m=>m.text+str(sym.zws)))])
          parbreak()
        }
      }
    }
    if part!="title"{pagebreak(weak:true)}
  }
  if part!="title"{
    counter(page).update(1)
    let has-note(x)=if x==none{false}else if x.func()==footnote{true}else if x.has("children"){x.children.any(has-note)}else if x.has("body") and x.func() not in (text,raw){has-note(x.body)}else{false}
    let reserve=if has-note(slots.body) or has-note(slots.at("appendix",default:none)){14pt}else{0pt}
    set page(margin:(top:23mm,bottom:25mm+reserve,left:20mm,right:70mm),header-ascent:5.3mm,footer-descent:reserve,header:context{
      if counter(page).get().first()>1{folio()}
    },footer:context{
      if counter(page).get().first()==1{align(center,pad(left:15pt,str(counter(page).get().first())))}
    })
    v(60.9pt)
    title()
    if keys.len()>0 or has(abs){
      block(width:100%,inset:(left:55pt,right:55pt),above:13pt,below:13pt,{
        set text(size:9pt,top-edge:9pt)
        set par(first-line-indent:0pt,leading:2pt,spacing:2pt,justify:false)
        if keys.len()>0{[#strong[Keywords:] #keys.join(", ")];parbreak()}
        if has(abs){[#strong[Abstract:] #abs]}
      })
    }
    set heading(numbering:(..ns)=>{let a=ns.pos();a.map(str).join(".") + if a.len()==1{"."}else{""}})
    show heading:k=>context{
      let l=k.level
      let hh=if l <= 2{13pt}else{11pt}
      let b=if l==1{upper(k.body)}else{k.body}
      let n=if k.numbering==none{none}else{counter(heading).display(k.numbering)}
      block(width:100%,above:if l==1{26pt}else{13pt},below:13pt,sticky:true,{
        set text(size:hh,top-edge:hh,weight:"bold")
        set par(first-line-indent:0pt,justify:false,leading:2pt)
        if n==none{b}else{grid(columns:(42.5pt,1fr),n,b)}
      })
    }
    set math.equation(numbering:"(1)",number-align:right)
    set figure(placement:none,gap:6pt)
    show figure.where(kind:table):set figure.caption(position:top)
    show figure.where(kind:table):set block(breakable:true)
    show figure.caption:c=>block(sticky:c.kind == table,width:100%,align(if c.supplement==[Table]{left}else{center},text(size:9pt,top-edge:9pt,[#if c.numbering!=none{[#emph(c.supplement) #c.counter.display(c.numbering). ]}#c.body])))
    show table.cell:c=>text(size:9pt,top-edge:9pt,weight:if c.y==0{"bold"}else{"regular"},c)
    set table(stroke:(x:none,y:.45pt),inset:(x:4pt,y:3pt))
    set footnote(numbering:"1")
    show footnote.entry:set text(size:9pt,top-edge:9pt)
    slots.body
    if has(slots.at("appendix",default:none)){band("Appendix");slots.appendix;parbreak()}
    if not blind{
      emit("Author contributions",get("author_contributions"))
      emit("Ethics declaration",get("ethics_declaration"))
      emit("Acknowledgement",slots.at("acknowledgements",default:none))
      emit("Funding",get("funding_statement"))
    }
    let rr=slots.at("bib_entries",default:())
    if rr.len()>0 or has(slots.at("bibliography",default:none)){
      band("References")
      {
        set text(size:9pt,top-edge:9pt)
        slots.at("bib_manual", default: none)
        if rr.len()>0{oni-bib-default(mode:"hanging",entries:rr,hanging-indent:12pt,leading:2pt,entry-spacing:2pt)}
      }
    }
  }
}
