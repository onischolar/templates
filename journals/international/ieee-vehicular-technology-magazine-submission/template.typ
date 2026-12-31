#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  let slots = if meta.is_blind {slots + ("ai-declaration": slots.at("ai-declaration-blind", default: none))} else {slots}
  show:oni-academic-defaults.with(quote-inset:17pt)
  let g(k,d:"")=meta.at(k,default:d)
  let s(k)=slots.at(k,default:none)
  let has(x)=x not in (none,"",[],[ ],())
  let named=not meta.is_blind
  let authors=if named{meta.authors}else{()}
  let mode=g("document_part",d:"main")
  let head(c)=heading(numbering:none,c)
  let section(k,c)=if has(s(k)){head(c);s(k)}
  let refs()=if has(s("bibliography")) or has(s("bib_manual")){
    head([References])
    render-bib(s("bibliography"),size:8pt,leading:2pt,entry-spacing:2pt,hanging-indent:18.15pt)
  }
  let unit(a)=a.at("affiliation_list",default:()).map(u=>if has(u.at("name_en",default:"")){u.name_en}else{u.at("name",default:"")}).filter(has).dedup()
  set document(title:meta.title,author:authors.map(a=>a.name),keywords:meta.keywords_list)
  set page(width:568.1pt,height:774pt,margin:(x:45.35pt,top:56.7pt,bottom:63.8pt),columns:2,numbering:none)
  set columns(gutter:17.6pt)
  set text(font:latin-serif,size:9pt,top-edge:1em,bottom-edge:0pt)
  set par(leading:3pt,spacing:3pt,justify:true,first-line-indent:(amount:17pt,all:true))
  set heading(numbering:none)
  show heading:set text(font:("Arial",)+latin-sans,size:10pt,weight:"bold")
  show heading:set par(first-line-indent:0pt,justify:false)
  show heading:set block(width:100%,above:12pt,below:1pt,sticky:true)
  show heading.where(level:2):set text(weight:"regular",style:"italic")
  show heading.where(level:2):set block(below:3pt)
  show heading.where(level:3):set text(size:9pt,style:"normal")
  show heading.where(level:4).or(heading.where(level:5)):set text(size:9pt,weight:"regular",style:"italic")
  show quote.where(block:true):set text(font:("Century Schoolbook",)+latin-serif,style:"italic")
  set math.equation(numbering:"(1)")
  show figure.where(kind:image):set figure(supplement:[Figure])
  show figure.where(kind:table):set figure(supplement:[Table])
  show figure.where(kind:table):set figure.caption(position:bottom)
  set figure(gap:6pt)
  set figure.caption(separator:[ ])
  show figure.caption:set text(font:("Arial",)+latin-sans,size:8pt,style:"italic")
  show figure.caption:set par(first-line-indent:0pt,justify:false,leading:2pt,spacing:2pt)
  show figure.caption:c=>context{
    let mark=if c.numbering==none{[]}else{strong([#c.supplement #c.counter.display(c.numbering)])}
    block(width:100%,above:2pt,below:4pt,[#mark#if mark!=[]{h(.4em)}#c.body])
  }
  set table(stroke:.5pt,inset:(x:2.8pt,y:2pt))
  show table:set text(size:8pt)
  show table.cell:set par(first-line-indent:0pt,justify:false,leading:2pt,spacing:2pt)
  // A note is preserved as a linked endnote, using the printed magazine's symbol or numeric mark.
  let mark(i,n)=if n<=2{("†","‡").at(i)}else{str(i+1)}
  let target(i)=label("vtm-note-"+str(i))
  set footnote.entry(separator:none,clearance:0pt,gap:0pt)
  show footnote.entry:_=>none
  show footnote:n=>context {
    let notes=query(footnote)
    let i=notes.position(x=>x.location()==n.location())
    if i!=none{super(link(target(i),mark(i,notes.len())))}
  }
  let notes()=context{
    let ns=query(footnote)
    if ns.len()>0{
      head([Notes])
      for (i,n) in ns.enumerate(){
        block(width:100%,text(size:8pt,{
          set par(first-line-indent:0pt,leading:2pt,spacing:2pt)
          [#metadata(none)#target(i)#super(link(n.location(),mark(i,ns.len())))#h(.35em)#n.body]
        }))
      }
    }
  }
  let title()={
    if has(meta.title){
      block(width:100%,below:6pt,sticky:true,{
        set par(first-line-indent:0pt,justify:false,leading:4pt,spacing:4pt)
        text(font:("Arial",)+latin-sans,size:30pt,weight:"bold",meta.title)
        if has(g("subtitle")){linebreak();text(font:("Arial",)+latin-sans,size:30pt,weight:"bold",g("subtitle"))}
      })
    }
  }
  if mode=="cover-letter"{
    set page(columns:1,margin:1in)
    title()
    if named{s("cover-letter")}
    return
  }
  if mode=="supplement"{
    set page(columns:1,margin:1in)
    title()
    section("supplementary",[Supplementary material])
    notes()
    refs()
    return
  }
  if named and has(s("cover-letter")){
    block(width:100%,below:9pt,[
      #strong[Cover letter] #parbreak()#s("cover-letter")
    ])
  }
  if has(s("abstract")){
    block(width:100%,below:9pt,{
      set par(first-line-indent:0pt)
      emph(s("abstract"))
    })
  }
  title()
  if authors.len()>0{
    block(width:100%,below:6pt,{
      set par(first-line-indent:0pt,justify:false,leading:3pt,spacing:3pt)
      text(font:("Arial",)+latin-sans,size:10pt,weight:"bold",
        authors.map(a=>[#a.name#if unit(a).len()>0{[, #unit(a).join("; ")]}]).join([; ]))
    })
  }
  if meta.keywords_list.len()>0{block(width:100%,below:4pt,[#emph[Keywords:] #meta.keywords_list.join(", ")])}
  s("body")
  if has(s("appendix")){
    let a=s("appendix")
    let nodes=if a.has("children"){a.children}else{(a,)}
    let major=nodes.filter(x=>x.func()==heading and x.depth==1)
    counter(heading).update(0)
    {
      set heading(numbering:"A.1",supplement:[Appendix])
      if major.len()==0{heading(numbering:"A.1")[Appendix]}
      show heading.where(level:1):h=>context{
        block(width:100%,sticky:true,above:12pt,below:1pt,[Appendix #numbering("A",counter(heading).at(h.location()).first())#if h.body not in ([Appendix],[],[ ]){[. #h.body]}])
      }
      a
    }
  }
  notes()
  refs()
  if named{
    section("acknowledgements",[Acknowledgements])
    section("funding",[Funding])
    section("author-contributions",[Author Contributions])
    section("competing-interests",[Competing Interests])
    section("author-note",[Author Note])
    section("contact-details",[Contact Details])
  }
  section("ai-declaration",[AI Use])
  section(if named{"data-availability"}else{"data-availability-blind"},[Data Availability])
  if named and (has(s("biography")) or has(s("author-biographies"))){
    block(width:100%,above:8pt,{
      set par(first-line-indent:0pt)
      emph([#s("biography") #s("author-biographies")])
    })
  }
  if has(s("supplementary")){
    if mode=="preview"{section("supplementary",[Supplementary Material])}
    else{block(width:100%,above:5pt,text(style:"italic")[Supplementary material accompanies this manuscript separately.])}
  }
}
