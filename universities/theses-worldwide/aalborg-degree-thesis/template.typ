#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  let s(k)=slots.at(k,default:none)
  let has(k)=s(k) not in (none,"",[],[ ],())
  let g(k,d:"")=meta.at(k,default:d)
  let local=g("language",d:"en")=="da"
  let tr(a,b)=if local{b}else{a}
  let title=g("title")
  let names=if meta.is_blind{()}else{meta.authors.map(a=>a.name)}
  let seq(c)=if c.has("children"){c.children.map(seq).flatten()}else{(c,)}
  let is-chapter(c)=c.func()==heading and {let l=c.fields().at("level",default:auto);if l==auto{c.fields().at("depth",default:1)==1}else{l==1}}
  let body=if has("body"){seq(s("body"))}else{()}
  let app=if has("appendix"){seq(s("appendix"))}else{()}
  let work=("body","abstract","abstract-en","abstract-da","acknowledgements","bibliography","bib_manual","appendix","cv").any(has)
  let arial=("Arial",)+latin-sans
  let times=("Times New Roman",)+latin-serif
  set document(title:if title in (none,"",[]){[Thesis]}else{title},author:names)
  show: oni-academic-defaults
  set page(width:170mm,height:240mm,margin:25mm,numbering:none)
  set text(font:times,size:10pt,lang:tr("en","da"),fill:cmyk(0%,0%,0%,100%),top-edge:10pt,bottom-edge:0pt)
  set par(first-line-indent:0pt,leading:2pt,spacing:8pt)
  {
    set align(center)
    v(35mm)
    block(width:100%,{set text(font:arial,size:18pt,weight:"bold",top-edge:18pt,bottom-edge:0pt);set par(leading:3pt,spacing:3pt);title})
    v(16pt)
    for n in names{block(n)}
    if work {
      v(18pt)
      text(12pt,tr([PhD thesis],[Ph.d.-afhandling]))
      if g("faculty")!=""{parbreak();g("faculty")}
      parbreak()
      [Aalborg University]
      if g("date")!=""{parbreak();g("date")}
    }
  }
  if work{
    pagebreak()
    set text(size:10pt)
    let field(label,k)=if g(k)!=""{strong(label);linebreak();g(k);parbreak()}
    field(tr([Thesis submitted:],[Afhandling indleveret:]),"date")
    if not meta.is_blind{
      field(tr([PhD supervisor:],[Ph.d.-vejleder:]),"supervisor")
      field(tr([Assistant PhD supervisor:],[Medvejleder:]),"assistant_supervisor")
      field(tr([PhD committee:],[Bedømmelsesudvalg:]),"committee")
    }
    field([PhD Series:],"series")
    field([ISSN:],"issn")
    field([ISBN:],"isbn")
    [Aalborg University Press]
    if names.len()>0{parbreak();[© #names.join(", ")]}
    pagebreak(weak:true)
    let right-page()={
      [#metadata("before") <aau-right-before>]
      pagebreak(weak:true,to:"odd")
      [#metadata("after") <aau-right-after>]
    }
    let blank-page()={
      let before=query(<aau-right-before>)
      let after=query(<aau-right-after>)
      before.zip(after).any(pair=>pair.at(0).location().page() < here().page() and here().page() < pair.at(1).location().page())
    }
    set page(numbering:"1",number-align:center+bottom,
      header:context if not blank-page() and g("running_title")!=""{align(center,text(font:arial,size:9pt,g("running_title")))},
      footer:context if not blank-page(){align(center,counter(page).display("1"))}
    )
    set heading(numbering:"1.1")
    show heading:set text(font:arial,weight:"bold",size:10pt)
    show heading:set block(width:100%,above:18pt,below:8pt,sticky:true)
    show heading.where(level:1):set text(size:18pt,top-edge:18pt,bottom-edge:0pt)
    show heading.where(level:2):set text(size:11pt,top-edge:11pt,bottom-edge:0pt)
    show heading.where(level:1):it=>block(width:100%,below:8pt,sticky:true,upper([#if it.numbering!=none{counter(heading).display(it.numbering);[ ]}#it.body]))
    show heading.where(level:2):it=>block(width:100%,above:18pt,below:8pt,sticky:true,upper([#if it.numbering!=none{counter(heading).display(it.numbering);[ ]}#it.body]))
    show heading.where(level:3):it=>block(width:100%,above:16pt,below:8pt,sticky:true,upper([#if it.numbering!=none{counter(heading).display(it.numbering);[ ]}#it.body]))
    show heading.where(level:4):set text(size:10pt)
    show heading.where(level:5):set text(size:10pt,weight:"regular")
    show heading.where(level:6):set text(size:10pt,weight:"regular",style:"italic")
    show heading:set par(first-line-indent:0pt,leading:3pt,spacing:8pt)
    let major(n,c,outlined:true)={
      pagebreak(weak:true)
      heading(level:1,numbering:none,outlined:outlined,n)
      c
    }
    if has("acknowledgements") and not meta.is_blind{major(tr([Acknowledgements],[Forord]),s("acknowledgements"))}
    let abstract(k,label,generic)=if has(k) or (generic and has("abstract")){
      major(label,{
        if generic and has("abstract"){s("abstract")}
        if has(k) and (not generic or not has("abstract") or s(k)!=s("abstract")){
          if generic and has("abstract"){parbreak()}
          s(k)
        }
      })
    }
    abstract("abstract-en",[Abstract],not local)
    abstract("abstract-da",[Resumé],local)
    if has("body") or has("appendix"){
      major(tr([Table of contents],[Indholdsfortegnelse]),{
        set par(first-line-indent:0pt,leading:2pt,spacing:2pt)
        show outline.entry:e=>block(above:if e.level==1{7pt}else{0pt},below:0pt,sticky:e.level==1,e)
        outline(title:none,depth:3,indent:10pt)
      },outlined:false)
    }
    set figure(numbering:"1",gap:6pt)
    set figure.caption(separator:[. ])
    show figure:set block(above:10pt,below:10pt)
    show figure.caption:set text(size:9pt)
    show figure.caption:set block(width:100%)
    show figure.caption:set align(left)
    show figure.where(kind:table):set figure.caption(position:top)
    show figure.where(kind:table):set figure(supplement:tr([Table],[Tabel]))
    show figure.where(kind:image):set figure.caption(position:bottom)
    show figure.where(kind:image):set figure(supplement:tr([Figure],[Figur]))
    set table(align:left+top,inset:(x:3pt,y:3pt))
    show table:set par(first-line-indent:0pt,leading:2pt,spacing:2pt)
    set math.equation(numbering:"(1)")
    show footnote.entry:set text(size:9pt)
    show footnote.entry:set par(first-line-indent:0pt,leading:2pt,spacing:2pt)
    for node in body{
      if is-chapter(node){right-page()}
      node
    }
    if has("bibliography") or has("bib_manual"){
      major(tr([References],[Referencer]),{
        set par(first-line-indent:0pt,leading:2pt,spacing:4pt)
        if has("bibliography"){render-bib(s("bibliography"),hanging-indent:10pt,leading:2pt,entry-spacing:4pt)}
        else{s("bib_manual")}
      })
    }
    if has("appendix"){
      right-page()
      counter(heading).update(0)
      {
        let a=tr([Appendix],[Bilag])
        set heading(numbering:"A",supplement:a)
        show heading.where(level:1):set heading(numbering:"A",supplement:a)
        show heading.where(level:1):it=>{
          let b=it.body
          let parts=seq(b)
          if parts.len()>=4 and parts.at(0).func()==text and parts.at(1).func()==text{
            if parts.at(0).text in ("Appendix","Bilag") and parts.at(1).text==":" and parts.at(2)==[ ]{b=parts.slice(3).join()}
          }
          block(width:100%,below:8pt,sticky:true,[#a #counter(heading).display("A"): #b])
        }
        show heading.where(level:2):set heading(numbering:"A.1")
        if not app.any(is-chapter){heading(level:1,tr([Supplementary material],[Supplerende materiale]))}
        for node in app{if is-chapter(node){right-page()};node}
      }
    }
    if has("cv") and not meta.is_blind{major([CV],s("cv"))}
  }
}
