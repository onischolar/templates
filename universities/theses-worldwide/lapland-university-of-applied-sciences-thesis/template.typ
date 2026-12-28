#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults.with(table-align:left)
  let get(k,d:"")=meta.at(k,default:d)
  let at(k)=slots.at(k,default:none)
  let has(x)=x not in (none,"",[],[ ],())
  let named=not meta.is_blind
  let persons=if named{meta.authors.sorted(key:a=>lower(a.at("surname",default:a.at("family_name",default:a.name.split(" ").last()))))}else{()}
  let names=persons.map(a=>a.name)
  let author=names.join(", ")
  let master=get("document_kind")=="master"
  let kind=if master{[Master’s thesis]}else{[Bachelor’s thesis]}
  let work=("abstract","abstract-en","abstract-fi","body","bibliography","bib_manual","appendix","acknowledgements","abbreviations").any(k=>has(at(k)))
  set document(title:meta.title,author:names)
  let next()=pagebreak(weak:true)
  let nodes(x)=if x.has("children"){x.children}else{(x,)}
  let root(x)=x.func()==heading and x.fields().at("depth",default:x.fields().at("level",default:1))==1
  set text(font:("Arial",)+latin-sans,size:12pt,lang:"en",fill:black,top-edge:1em,bottom-edge:0pt)
  set par(leading:8.7pt,spacing:20.7pt,first-line-indent:0pt,justify:true)
  show heading:set text(size:12pt,weight:"bold")
  show heading:set par(leading:7.9pt,spacing:7.9pt,first-line-indent:0pt)
  show heading:set block(width:100%,above:24pt,below:12pt,sticky:true)
  show heading.where(level:1):set text(size:12pt)
  show heading.where(level:3):set text(size:12pt)
  show heading.where(level:4):set text(size:12pt,style:"italic")
  show heading.where(level:5):set text(size:12pt,style:"italic")
  set figure(numbering:"1",gap:6.5pt)
  show figure:set align(left)
  show figure.caption:it=>context if it.kind in (image,table){
    block(width:100%,sticky:true,{
      set par(leading:2pt,spacing:4pt,first-line-indent:0pt)
      align(left,[#it.supplement#if it.numbering!=none{[ #it.counter.display(it.numbering).]} #it.body])
    })
  }else{it}
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:image):set figure.caption(position:bottom)
  set table(align:left+top)
  show table:set par(leading:4pt,spacing:4pt,first-line-indent:0pt)
  show quote.where(block:true):set text(size:12pt)
  show quote.where(block:true):set par(leading:2pt,spacing:12pt,first-line-indent:0pt)
  show quote.where(block:true):set block(inset:(left:10mm))
  show footnote.entry:set text(size:10pt)
  show footnote.entry:set par(leading:2pt,spacing:4pt,first-line-indent:0pt)
  let centerline(s,size:12pt)=align(center,block(width:100%,text(size:size,s)))
  let covernames=persons.map(a=>{
    let n=a.name.split(" ")
    if n.len()>1{n.last()+" "+n.slice(0,-1).join(" ")}else{a.name}
  }).join(", ")
  set page(paper:"a4",margin:(top:20mm,bottom:20mm,left:40mm,right:20mm),numbering:none)
  place(top+left,dx:6mm,dy:2mm,image("lapland-uas-logo.jpg",width:47.6mm,alt:"Lapland University of Applied Sciences"))
  {
    set par(leading:5pt,spacing:5pt,justify:false)
    v(340pt)
    centerline(meta.title,size:16pt)
    if has(get("subtitle")){v(10pt);centerline(get("subtitle"),size:14pt)}
    v(1fr)
    if named and has(get("commissioner")){centerline(get("commissioner"));v(10pt)}
    if has(covernames){centerline(covernames);v(10pt)}
    centerline([Thesis])
    v(9pt)
    if has(get("programme")){centerline(get("programme"))}
    if has(get("degree")){centerline(get("degree"))}
    if has(get("year")){v(12pt);centerline(get("year"),size:16pt)}
    v(12pt)
  }
  if work{
    let front(t,b,listed:false)={
      next()
      show heading:set block(width:100%,above:0pt,below:16pt,sticky:true)
      heading(level:1,numbering:none,outlined:listed,t)
      b
    }
    let abstractpage(b,fi:false)={
      next()
      set text(lang:if fi{"fi"}else{"en"})
      set par(leading:2pt,spacing:12pt,first-line-indent:0pt,justify:false)
      align(right,block(width:58%,{
        if has(get("programme")){get("programme");parbreak()}
        if has(get("degree")){get("degree");parbreak()}
        kind
      }))
      heading(level:1,numbering:none,outlined:false,if fi{[Tiivistelmä]}else{[Abstract]})
      let tr(f,e)=if fi{f}else{e}
      grid(columns:(30mm,1fr,auto),row-gutter:5pt,align:left,
        tr([Tekijä(t)],[Author(s)]),author,[#tr([Vuosi],[Year]) #get("year")],
        tr([Ohjaaja(t)],[Supervisor(s)]),if named{get("advisor")}else{""},[],
        tr([Toimeksiantaja],[Commissioned by]),if named{get("commissioner")}else{""},[],
        tr([Työn nimi],[Subject of thesis]),meta.title,[],
        tr([Sivu- ja liitesivumäärä],[Number of pages]),context {
          let a=query(<lap-app-start>)
          let n=counter(page).final().first()
          let first=if a.len()>0{a.first().location().page()-1}else{n}
          [#first + #(n - first)]
        },[])
      v(12pt)
      b
      let ks=if fi{meta.at("keywords_list",default:())}else{meta.keywords_list}
      if ks.len()>0{v(12pt);[#tr([Avainsanat],[Keywords]) #ks.join(", ")]}
      if has(get("other_information")){parbreak();[#tr([Muita tietoja],[Other information]) #get("other_information")]}
    }
    if has(at("abstract")) and has(at("abstract-en")){abstractpage([#at("abstract") #parbreak() #at("abstract-en")])}
    else if has(at("abstract")){abstractpage(at("abstract"))}
    else if has(at("abstract-en")){abstractpage(at("abstract-en"))}
    if has(at("abstract-fi")){abstractpage(at("abstract-fi"),fi:true)}
    if named and has(at("acknowledgements")){front([ACKNOWLEDGEMENTS],at("acknowledgements"))}
    if has(at("body")) or has(at("bibliography")) or has(at("bib_manual")) or has(at("appendix")){
      front([CONTENTS],{
        set par(leading:4pt,spacing:4pt,first-line-indent:0pt)
        outline(title:none,depth:3,indent:14pt)
      })
      next()
      let folio()=align(center,move(dx:-10mm,str(here().page())))
      set page(numbering:"1",footer:none,header-ascent:8pt,header:context folio())
      if has(at("abbreviations")){heading(level:1,numbering:none,[ABBREVIATIONS]);at("abbreviations");next()}
      if has(at("body")){
        counter(heading).update(0)
        set heading(numbering:"1.1",supplement:[Chapter])
        show heading.where(level:2):set heading(supplement:[Section])
        show heading.where(level:3):set heading(supplement:[Section])
        show heading.where(level:1):it=>{next();block(width:100%,above:0pt,below:16pt,sticky:true,[#counter(heading).at(it.location()).first() #h(8pt) #upper(it.body)])}
        at("body")
      }
      if has(at("bibliography")) or has(at("bib_manual")){
        front([REFERENCES],{
          if has(at("bibliography")){render-bib(at("bibliography"),hanging-indent:0pt,leading:2pt,entry-spacing:12pt)}else{at("bib_manual")}
        },listed:true)
      }
      let ap=[Appendix]
      if has(at("appendix")){
        front([APPENDICES],{
          set par(leading:4pt,spacing:8pt,first-line-indent:0pt)
          context for h in query(heading.where(level:1,supplement:ap)){
            link(h.location(),[Appendix #counter(heading).at(h.location()).first(). #h.body])
            parbreak()
          }
        },listed:true)
        next()
        set page(margin:(top:32mm,bottom:20mm,left:40mm,right:20mm),header-ascent:42pt,header:context{
          folio()
          let hs=query(heading.where(level:1,supplement:ap))
          let cur=here().page()
          let a=hs.filter(h=>h.location().page()<=cur)
          if a.len()>0{
            let h=a.last()
            let p0=h.location().page()
            let later=hs.filter(x=>x.location().page()>cur)
            let p1=if later.len()>0{later.first().location().page()-1}else{counter(page).final().first()}
            let n=counter(heading).at(h.location()).first()
            if p1>p0{
              place(top+right,dy:18pt,[Appendix #n #str(cur - p0 + 1)#("(" + str(p1 - p0 + 1) + ")")])
            }
            if cur>p0{place(top+left,dy:18pt,strong(h.body))}
          }
        })
        [#metadata(none)<lap-app-start>]
        counter(heading).update(0)
        set heading(numbering:"1.1",supplement:ap,outlined:false)
        show heading.where(level:1):it=>context{
          if counter(heading).at(it.location()).first()>1{next()}
          block(width:100%,above:0pt,below:16pt,sticky:true,[Appendix #counter(heading).at(it.location()).first(). #it.body])
        }
        show heading.where(level:2):set heading(supplement:[Section])
        if not nodes(at("appendix")).any(root){heading(level:1,[Supplementary material])}
        at("appendix")
      }
    }
  }
}
