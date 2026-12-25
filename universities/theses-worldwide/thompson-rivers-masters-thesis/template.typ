#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults
  let g(k,d:"")={let x=meta.at(k,default:d);if x in (none,""){d}else{x}}
  let s(k)=slots.at(k,default:none)
  let ok(x)=x not in (none,"",[],[ ])
  let blind=meta.is_blind
  let names=if blind{()}else{meta.authors.map(a=>a.name)}
  let who=names.join(", ")
  let degree=g("degree")
  let date=(upper(g("month")),g("year")).filter(ok).join(", ")
  let peers=if blind{()}else{g("committee").split("\n").map(x=>x.replace(regex("^\\s+|\\s+$"),"")).filter(ok)}
  let marg=(top:1in,right:1in,bottom:1in,left:1.25in)
  let parts(x)=if x.has("children"){x.children.map(parts).flatten()}else{(x,)}
  let is-chapter(x)=x.func()==heading and (x.fields().at("level",default:auto)==1 or (x.fields().at("level",default:auto)==auto and x.fields().at("depth",default:1)==1))
  let short(x,at:center,after:0pt,leading:1.8pt)=block(width:100%,above:0pt,below:after,sticky:true,{
    set par(first-line-indent:0pt,leading:leading,spacing:leading,justify:false)
    align(at,x)
  })
  set document(title:meta.title,author:names,description:g("subject"),keywords:meta.at("keywords",default:()))
  set text(font:latin-serif,size:12pt,lang:"en",region:"CA",fill:black,top-edge:1em,bottom-edge:0pt)
  set par(leading:8.7pt,spacing:8.7pt,first-line-indent:(amount:15pt,all:true),justify:false)
  set page(paper:"us-letter",margin:marg,header:none,footer:none,numbering:none)
  page(paper:"us-letter",margin:marg,header:none,footer:none,numbering:none,{
    v(11.1pt)
    short([THOMPSON RIVERS UNIVERSITY],after:65.3pt)
    short(meta.title,after:39.6pt,leading:15.6pt)
    short([by],after:39.6pt)
    if ok(who){short(who,after:79.2pt)}else{v(91.2pt)}
    short([A THESIS SUBMITTED IN PARTIAL FULFILLMENT\
      OF THE REQUIREMENTS FOR THE DEGREE OF],after:15.6pt)
    if ok(degree){short(degree,after:43.2pt)}else{v(55.2pt)}
    short([KAMLOOPS, BRITISH COLUMBIA],after:28.6pt)
    if ok(date){short(date,after:26.4pt)}else{v(38.4pt)}
    if peers.len()>0{short(peers.map(x=>[ #x ]).join(linebreak()),after:calc.max(8pt,86.6pt - 13.8pt*(peers.len() - 1)))}
    else{v(98.6pt)}
    if not blind and ok(who){short([© #who#if ok(g("year")){[, #g("year")]}])}
  })
  let roman=context place(top+center,dx:-9pt,dy:2pt,emph(counter(page).display("i")))
  let arabic=context align(right,counter(page).display("1"))
  set page(numbering:"i",margin:(top:1in,right:1in,bottom:102pt,left:1.25in),footer-descent:0pt,footer:roman)
  counter(page).update(2)
  let original-heading(x,body)={
    let fields=x.fields()
    let tag=fields.remove("label",default:none)
    let old-body=fields.remove("body")
    fields.insert("numbering",none)
    let hd=heading(..fields,body)
    if tag!=none{[#hd#tag]}else{hd}
  }

  set heading(numbering:none)
  show heading: x=>{
    if x.level==1 and x.numbering!=none{pagebreak(weak:true)}
    block(width:100%,above:8.7pt,below:8.7pt,sticky:true,{
      set par(leading:1.8pt,spacing:1.8pt,first-line-indent:0pt)
      align(if x.level==1{center}else{left},x)
    })
  }
  let h(t,listed:true)=heading(level:1,numbering:none,outlined:listed,t)
  let front(k,t,listed:false)={
    if ok(s(k)){
      h(t,listed:listed)
      v(20.7pt)
      s(k)
      pagebreak(weak:true)
    }
  }
  if ok(s("abstract")){
    h([ABSTRACT],listed:false)
    v(20.7pt)
    s("abstract")
    let keys=meta.keywords_list
    if keys.len()>0{
      v(20.7pt)
      short([Keywords: #keys.join(", ")],at:left)
    }
    pagebreak(weak:true)
  }
  if not blind{
    front("acknowledgements",[ACKNOWLEDGEMENTS])
    front("dedication",[DEDICATION])
  }
  let main=ok(s("body")) or ok(s("appendix")) or ok(s("bibliography"))
  let entries(el)={
    set par(first-line-indent:0pt,leading:1.8pt,spacing:8.7pt)
    el
  }
  let figures=figure.where(kind:image,outlined:true)
  let tables=figure.where(kind:table,outlined:true)
  if main or ok(s("abstract")){
    h([TABLE OF CONTENTS],listed:false)
    entries(outline(title:none,target:heading.where(outlined:true),depth:3,indent:18pt))
    pagebreak(weak:true)
    let show-list(t,q)=context{
      if query(q).len()>0{
        h(t)
        entries(outline(title:none,target:q))
        pagebreak(weak:true)
      }
    }
    show-list([LIST OF TABLES],tables)
    show-list([LIST OF FIGURES],figures)
  }
  front("nomenclature",[NOMENCLATURE],listed:true)
  if main{
    set page(numbering:"1",margin:marg,footer-descent:0pt,footer:arabic)
    counter(page).update(1)
    set figure(gap:6pt)
    show figure.where(kind:table):set figure(supplement:[Table],numbering:"1")
    show figure.where(kind:image):set figure(supplement:[Figure],numbering:"1")
    show figure.where(kind:table):set figure.caption(position:top)
    show figure.where(kind:image):set figure.caption(position:bottom)
    show figure.where(kind:table):set block(breakable:true,above:20.7pt,below:29.4pt)
    show figure.where(kind:image): f=>context{
      let gap=text.size+par.leading
      if f.placement==none{block(above:gap,below:29.4pt,f)}
      else{set place(clearance:calc.max(29.4pt,place.clearance.to-absolute()));f}
    }
    show figure.caption: x=>block(width:100%,sticky:x.kind==table,{
      set par(first-line-indent:0pt,leading:1.8pt,spacing:1.8pt)
      align(left,[#x.supplement #x.counter.display(x.numbering). #x.body])
    })
    set table(align:left+top)
    show table.cell:set par(first-line-indent:0pt,leading:1.8pt,spacing:1.8pt)
    show footnote.entry:set text(size:12pt)
    show footnote.entry:it=>pad(bottom:15pt,it)
    show footnote.entry:set par(first-line-indent:0pt,leading:1.8pt,spacing:1.8pt)
    if ok(s("body")){
      set heading(numbering:(..n)=>[CHAPTER #n.pos().first():])
      show heading.where(level:2):set heading(numbering:none)
      show heading.where(level:3):set heading(numbering:none)
      show heading.where(level:4):set heading(numbering:none)
      show heading.where(level:5):set heading(numbering:none)
      show heading.where(level:6):set heading(numbering:none)
      counter(heading).update(0)
      s("body")
    }
    if ok(s("bibliography")){
      pagebreak(weak:true)
      {
        set page(numbering:"1",footer:none)
        h([REFERENCES CITED])
        render-bib(s("bibliography"),size:12pt,leading:1.8pt,hanging-indent:0pt,entry-spacing:8.7pt)
        pagebreak(weak:true)
      }
    }
    if ok(s("appendix")){
      pagebreak(weak:true)
      let seq=parts(s("appendix"))
      let first=seq.position(is-chapter)
      if first!=none and first>0{
        let intro=seq.slice(0,first)

        seq=(seq.at(first),)+intro+seq.slice(first+1)
      }
      let count=seq.filter(is-chapter).len()
      let i=0
      if count==0{h([APPENDIX])}
      for x in seq{
        if is-chapter(x){
          if i>0{pagebreak(weak:true)}
          i+=1
          original-heading(x,if count==1{[APPENDIX: #x.body]}else{[APPENDIX #numbering("A",i): #x.body]})
        }else{x}
      }
    }
  }
}
