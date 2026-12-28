#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  let get(k,d:"")=meta.at(k,default:d)
  let at(k)=slots.at(k,default:none)
  let has(x)=x not in (none,"",[],[ ],())
  let name=if not meta.is_blind and meta.authors.len()>0{meta.authors.first().name}else{""}
  let font=("Times New Roman",)+latin-serif
  let sz=12pt
  let lead=15.6pt
  let single=2pt
  let members=((get("chair"),get("chair_degree"),if has(get("cochair")){"Co-Chair"}else{"Chair"}),
    (get("cochair"),get("cochair_degree"),"Co-Chair"),
    (get("urm"),get("urm_degree"),"University Research Methodologist"),
    (get("validator"),get("validator_degree"),"Panel Validator")).filter(x=>has(x.first()))
  let more=get("other_members").split("\n").filter(n=>n!="")
  let seq(c)=if c.has("children"){c.children.map(seq).flatten()}else{(c,)}
  let is-top(c)=c.func()==heading and {let l=c.fields().at("level",default:auto);if l==auto{c.fields().at("depth",default:1)==1}else{l==1}}
  let body=if has(at("body")){seq(at("body"))}else{()}
  let app=if has(at("appendix")){seq(at("appendix"))}else{()}
  let margins=(left:1.5in,right:1in,top:1in,bottom:1in)
  let foot(fmt)=context {
    let start=if fmt=="1"{query(<phoenix-body-start>).first(default:none)}else{query(<phoenix-front-start>).first(default:none)}
    if start!=none{align(center,move(dx:-.25in,text(size:12pt,numbering(fmt,here().page()-start.location().page()+if fmt=="1"{1}else{3}))))}
  }
  set document(title:meta.title,author:if has(name){(name,)}else{()})
  set page(paper:"us-letter",margin:(left:1.5in,right:1in,top:3in,bottom:1in),header:none,footer:none)
  set text(font:font,size:sz,lang:"en",hyphenate:false,top-edge:sz,bottom-edge:0pt)
  set par(first-line-indent:0pt,leading:lead,spacing:lead)
  align(center,{
    upper(meta.title)
    if has(name){linebreak();[by];linebreak();name}
    if has(get("copyright_year")){linebreak();[Copyright #get("copyright_year")]}
    v(70pt)
    {
      set par(first-line-indent:0pt,leading:single,spacing:single)
      [A Dissertation Presented in Partial Fulfillment of]
      linebreak()
      [the Requirements for the Degree]
      if has(get("degree_name")){linebreak();get("degree_name")}
      v(70pt)
      [University of Phoenix]
    }
  })
  if has(at("body")) or has(at("abstract")) or has(at("appendix")) or has(at("bibliography")){
    pagebreak(weak:true)
    {
      set par(first-line-indent:0pt,leading:single,spacing:single)
      align(center,[The Dissertation Committee for #name certifies approval of the following dissertation:])
      v(32pt)
      align(center,upper(meta.title))
      v(32pt)
      [Committee:]
      v(12pt)
      for (n,d,r) in members{
        align(center,[#n#if has(d){[, #d]}, #r])
        parbreak()
      }
      for n in more{align(center,n);parbreak()}
      v(36pt)
      for (n,d,r) in members{align(left,n);v(10pt)}
      for n in more{align(left,n);v(10pt)}
      v(10pt)
      if has(get("vice_provost",d:"Hinrich Eylers, PhD")){get("vice_provost",d:"Hinrich Eylers, PhD");linebreak()}
      [Vice Provost, College of Doctoral Studies]
      linebreak()
      [University of Phoenix]
      v(15pt)
      [Date Approved: #get("approval_date")]
    }
    pagebreak(weak:true)
    set page(margin:margins,numbering:"i",footer:foot("i"),footer-descent:24pt)
    counter(page).update(3)
    [#metadata(none) <phoenix-front-start>]
    let major(n,c,outlined:true,newpage:true)={
      if newpage{pagebreak(weak:true)}
      {
        show heading:set text(weight:if n==[References]{"bold"}else{"regular"},size:sz)
        show heading:set par(first-line-indent:0pt,leading:lead)
        show heading.where(level:1):it=>block(width:100%,above:0pt,below:lead,sticky:true,align(center,it.body))
        heading(level:1,numbering:none,outlined:outlined,n)
      }
      c
    }
    set par(first-line-indent:(amount:.5in,all:true),leading:lead,spacing:lead,justify:false)
    if has(at("abstract")){major([ABSTRACT],{set par(first-line-indent:0pt,leading:lead,spacing:lead);at("abstract")},outlined:false)}
    if not meta.is_blind and has(at("dedication")){major([DEDICATION],at("dedication"),outlined:false)}
    if not meta.is_blind and has(at("acknowledgements")){major([ACKNOWLEDGMENTS],at("acknowledgements"),outlined:false)}
    major([TABLE OF CONTENTS],{
      set par(first-line-indent:0pt,leading:single,spacing:lead)
      show outline.entry:e=>block(above:if e.level==1{lead}else{single},below:0pt,sticky:e.level==1,link(e.element.location(),e.indented(
        if e.level==1 and e.element.supplement==[Appendix] and e.element.numbering==none{[Appendix: ]}
        else if e.element.numbering==none{[]}
        else if e.level==1 and e.element.supplement==[Appendix]{[Appendix #numbering("A",counter(heading).at(e.element.location()).first()): ]}
        else if e.level==1{[Chapter #numbering("1",counter(heading).at(e.element.location()).first()): ]}
        else{e.prefix()},
        [#e.body() #box(width:1fr,repeat([.],gap:.07em)) #e.page()]
      )))
      outline(title:none,depth:int(get("toc_depth",d:"4")),indent:.5in)
    },outlined:false)
    for (k,n) in ((table,[LIST OF TABLES]),(image,[LIST OF FIGURES])){
      context {
        let target=figure.where(kind:k,outlined:true)
        if query(target).len()>1{
          major(n,{
            set par(first-line-indent:0pt,leading:single,spacing:lead)
            show outline.entry:e=>block(above:lead,below:0pt,link(e.element.location(),e.indented(
              [#e.prefix() ],
              [#e.body() #box(width:1fr,repeat([.],gap:.07em)) #e.page()]
            )))
            outline(title:none,target:target)
          })
        }
      }
    }
    if has(at("preface")){major([PREFACE],at("preface"))}
    pagebreak(weak:true)
    set page(numbering:"1",footer:foot("1"))
    counter(page).update(1)
    [#metadata(none) <phoenix-body-start>]
    show:oni-academic-defaults.with(continued:(p,last)=>if p==0{none}else{
      context pad(bottom:4pt,align(left,[Table #counter(figure.where(kind:table)).display("1") (Continued)]))
    })
    set par(first-line-indent:(amount:.5in,all:true),leading:lead,spacing:lead,justify:false)
    set heading(numbering:none)
    show heading:set text(size:sz)
    show heading.where(level:1):set par(first-line-indent:0pt,leading:lead,spacing:lead)
    show heading.where(level:2):set par(first-line-indent:0pt,leading:lead,spacing:lead)
    show heading.where(level:3):set par(first-line-indent:0pt,leading:lead,spacing:lead)
    show heading.where(level:4):set par(first-line-indent:0pt,leading:lead,spacing:lead)
    show heading.where(level:1):set heading(supplement:[Chapter],numbering:"1")
    show heading.where(level:1):it=>block(width:100%,above:0pt,below:lead,sticky:true,align(center,text(weight:"regular",[
      Chapter #context counter(heading).display("1") #linebreak() #it.body
    ])))
    show heading.where(level:2):it=>block(width:100%,above:lead,below:lead,sticky:true,align(center,strong(it.body)))
    show heading.where(level:3):it=>block(width:100%,above:lead,below:lead,sticky:true,align(left,strong(it.body)))
    show heading.where(level:4):it=>block(width:100%,above:lead,below:lead,sticky:true,align(left,strong(emph(it.body))))
    show heading.where(level:5):it=>strong[#it.body. ]
    show heading.where(level:6):it=>strong(emph[#it.body. ])
    set figure(numbering:"1",gap:6pt)
    show figure:set block(above:lead,below:lead)
    show figure.where(kind:table):set figure.caption(position:top)
    show figure.where(kind:image):set figure.caption(position:if true{top}else{bottom})
    show figure.caption:it=>block(width:100%,below:4pt,sticky:it.kind==table or true,{
      set par(first-line-indent:0pt,leading:single,spacing:single)
      align(left,[#strong[#it.supplement #context it.counter.display(it.numbering)] #linebreak() #emph(it.body)])
    })
    set math.equation(numbering:"(1)")
    set table(inset:(x:4pt,y:4pt),align:left+top)
    show table:set par(first-line-indent:0pt,leading:single,spacing:single)
    show table:set text(weight:"regular")
    show table:it=>{show strong:x=>x.body;it}
    show quote.where(block:true):set par(first-line-indent:0pt,leading:lead,spacing:lead)
    show footnote.entry:set text(size:sz)
    show footnote.entry:set par(first-line-indent:0pt,leading:single,spacing:lead)
    counter(heading).update(0)
    if has(at("body")){
      for node in seq(oni-run-in-headings(at("body"),levels:(5,6))){
        if is-top(node){pagebreak(weak:true)}
        node
      }
    }
    if has(at("bibliography")){
      major([References],{
        set par(first-line-indent:0pt,leading:single,spacing:lead)
        render-bib(at("bibliography"),hanging-indent:.5in,leading:lead,entry-spacing:lead)
      })
    }
    if has(at("appendix")){
      pagebreak(weak:true)
      counter(heading).update(0)
      set heading(numbering:none)
      show heading.where(level:1):set heading(supplement:[Appendix],numbering:if app.filter(is-top).len()>1{"A"}else{none})
      show heading.where(level:1):it=>{
        let title=align(center,strong([Appendix #if app.filter(is-top).len()>1{context counter(heading).display("A")} #linebreak() #it.body]))
        block(width:100%,above:0pt,below:lead,sticky:true,title)
      }
      if not app.any(is-top){heading(level:1,[Supplementary Material])}
      for node in seq(oni-run-in-headings(at("appendix"),levels:(5,6))){
        if is-top(node){pagebreak(weak:true)}
        node
      }
    }
    if has(at("vita")){major([AUTHOR BIOGRAPHY],at("vita"))}
  }
}
