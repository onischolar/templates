#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  let get(k,d:"")=meta.at(k,default:d)
  let at(k)=slots.at(k,default:none)
  let has(x)=x not in (none,"",[],[ ],())
  let name=if not meta.is_blind and meta.authors.len()>0{meta.authors.first().name}else{""}
  let sz=12pt
  let font=if get("font_family",d:"serif")=="sans"{latin-sans}else{latin-serif}
  let lead=15.6pt
  let single=sz*.15
  let entry-gap=if get("line_spacing")=="single"{sz*1.3}else{lead}
  let margins=(left:1in,right:1in,top:1in,bottom:1in)
  let seq(c)=if c.has("children"){c.children.map(seq).flatten()}else{(c,)}
  let is-top(c)=c.func()==heading and {let l=c.fields().at("level",default:auto);if l==auto{c.fields().at("depth",default:1)==1}else{l==1}}
  let app=if has(at("appendix")){seq(at("appendix"))}else{()}
  let folio()=context align(right,counter(page).display("1"))
  set document(title:meta.title,author:if has(name){(name,)}else{()})
  show:oni-academic-defaults
  set page(paper:"us-letter",margin:margins,header:folio(),header-ascent:36pt,footer:none)
  set text(font:font,size:sz,top-edge:sz,bottom-edge:0pt,lang:meta.lang_code)
  set par(first-line-indent:0pt,leading:lead,spacing:lead,justify:false)
  let doc=if get("document_kind",d:"thesis")=="dissertation"{"dissertation"}else{"thesis"}
  align(center,{
    upper(meta.title)
    v(lead)
    [by]
    if has(name){linebreak();name}
    v(lead)
    [A #doc submitted to the faculty of Radford University in partial fulfillment of the requirements for the degree of]
    if has(get("degree_name")){[ #get("degree_name")]}
    if has(get("program")){[ in the Department of #get("program")]}
    if has(get("advisor")){v(lead);[ #if doc=="dissertation"{"Dissertation Advisor"}else{"Thesis Advisor"}: #get("advisor")]}
    if has(get("graduation")){v(lead);get("graduation")}
    if has(get("copyright_year")) and has(name){v(lead);[© #get("copyright_year"), #name]}
  })
  if not meta.is_blind{
    let members=get("committee").split("\n").filter(x=>x!="")
    if members.len()>0{
      for (i,member) in members.enumerate(){
        v(28pt)
        line(length:100%,stroke:.6pt)
        grid(columns:(1fr,1fr),align:left+top,member,[Date],if i==0{[Thesis or Dissertation Advisor]}else{[Committee Member]},[])
      }
    }
  }
  let export-page=get("export_part",d:"manuscript")=="title"

  if not export-page and (has(at("body")) or has(at("abstract")) or has(at("bibliography")) or has(at("appendix"))){
    set par(first-line-indent:(amount:.5in,all:true),leading:lead,spacing:lead,justify:false)
    let major(n,c,outlined:false)={
      pagebreak(weak:true)
      {
        show heading:set text(size:sz,weight:"bold")
        show heading:set par(first-line-indent:0pt,leading:lead,spacing:lead)
        show heading.where(level:1):it=>block(width:100%,above:0pt,below:lead,sticky:true,align(center,it.body))
        heading(level:1,numbering:none,outlined:outlined,n)
      }
      c
    }
    if has(at("abstract-en")){
      major([ABSTRACT],{
        set text(lang:"en")
        set par(first-line-indent:0pt,leading:sz*1.3,spacing:sz*1.3)
        at("abstract-en")
        if meta.keywords_en_list.len()>0{parbreak();strong[Keywords: ];meta.keywords_en_list.join(", ")}
      })
    }
    if has(at("abstract")){
      major([ABSTRACT],{
        set par(first-line-indent:0pt,leading:sz*1.3,spacing:sz*1.3)
        at("abstract")
        v(lead)
        align(center,{if has(name){name};if has(get("degree_abbreviation")){[, #get("degree_abbreviation")]};linebreak();if has(get("program")){[Department of #get("program")]};if has(get("graduation")){[, #get("graduation")]};linebreak();[Radford University]})
      })
    }
    if not meta.is_blind and has(at("dedication")){major([DEDICATION],at("dedication"))}
    if not meta.is_blind and has(at("acknowledgements")){major([ACKNOWLEDGEMENTS],at("acknowledgements"))}
    major([TABLE OF CONTENTS],{
      set par(first-line-indent:0pt,leading:single,spacing:entry-gap)
      show outline.entry:e=>block(width:100%,above:if e.level==1{entry-gap+4pt}else{entry-gap},below:0pt,sticky:e.level==1,link(e.element.location(),e.indented(
        if e.element.supplement==[Appendix]{[Appendix #numbering("A",counter(heading).at(e.element.location()).first()): ]}
        else if e.element.numbering==none{[]}
        else if e.level==1{[Chapter #counter(heading).at(e.element.location()).first(): ]}
        else{e.prefix()},
        [#e.body() #box(width:1fr,repeat([.],gap:.07em)) #e.page()]
      )))
      outline(title:none,depth:4,indent:.25in)
    })
    for (k,n) in ((table,[LIST OF TABLES]),(image,[LIST OF FIGURES])){
      context{
        let target=figure.where(kind:k,outlined:true)
        if query(target).len()>0{
          major(n,{
            set par(first-line-indent:0pt,leading:single,spacing:entry-gap)
            outline(title:none,target:target)
          })
        }
      }
    }
    if has(at("symbols")){major([List of Symbols and Abbreviations],at("symbols"))}
    pagebreak(weak:true)
    // All pages are numbered continuously from the title page.
    set heading(numbering:"1.1")
    show heading.where(level:1):set heading(supplement:[Chapter])
    show heading:set text(size:sz,weight:"bold")
    show heading:set par(first-line-indent:0pt,leading:single,spacing:lead)
    show heading:set block(width:100%,above:lead+4pt,below:lead,sticky:true)
    show heading.where(level:1):it=>block(width:100%,above:0pt,below:lead,sticky:true,align(center,[
      CHAPTER #context counter(heading).display("1"): #upper(it.body)
    ]))
    show heading.where(level:4):set text(style:"italic")
    show heading.where(level:5):set text(weight:"regular",style:"italic")
    show heading.where(level:6):set text(weight:"regular")
    set math.equation(numbering:"(1)")
    set figure(numbering:"1",gap:6pt)
    show figure:set block(above:lead,below:lead)
    // The university checklist places figure and table pages separately after their first mention.
    show figure.where(kind:image):it=>{pagebreak(weak:true);it;pagebreak(weak:true)}
    show figure.where(kind:table):it=>{pagebreak(weak:true);it;pagebreak(weak:true)}
    show figure.caption:set block(width:100%,below:4pt)
    show figure.caption:set par(first-line-indent:0pt,leading:single,spacing:single)
    show figure.caption:set align(left)
    show figure.where(kind:table):set figure.caption(position:top)
    show figure.where(kind:image):set figure.caption(position:bottom)
    set table(inset:(x:4pt,y:4pt),align:left+top)
    show table:set par(first-line-indent:0pt,leading:single,spacing:single)
    show quote.where(block:true):set block(inset:(left:.5in,right:.5in))
    show quote.where(block:true):set par(first-line-indent:0pt,leading:single,spacing:single)
    show footnote.entry:set par(first-line-indent:0pt,leading:single,spacing:single)
    counter(heading).update(0)
    if has(at("body")){
      for node in seq(at("body")){if is-top(node){pagebreak(weak:true)};node}
    }
    if has(at("bibliography")){
      major([References],{
        set par(first-line-indent:0pt,leading:single,spacing:entry-gap)
        render-bib(at("bibliography"),hanging-indent:.5in,leading:single,entry-spacing:entry-gap)
      },outlined:true)
    }
    if has(at("appendix")){
      pagebreak(weak:true)
      counter(heading).update(0)
      set heading(numbering:"A.1",supplement:[Appendix])
      show heading.where(level:1):set heading(supplement:[Appendix])
      show heading.where(level:1):it=>block(width:100%,above:0pt,below:lead,sticky:true,align(center,[
        Appendix #context counter(heading).display("A"): #it.body
      ]))
      if not app.any(is-top){heading(level:1,[Supplementary Material])}
      for node in app{if is-top(node){pagebreak(weak:true)};node}
    }
  }
}
