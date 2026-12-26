#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  let get(k,d:"")=meta.at(k,default:d)
  let at(k)=slots.at(k,default:none)
  let has(x)=x not in (none,"",[],[ ],())
  let kind=get("degree",d:"thesis")
  let doc-kind=if kind=="dissertation"{"Dissertation"}else if kind=="professional"{"Professional Paper"}else{"Thesis"}
  let visible=not meta.is_blind
  let name=if visible and meta.authors.len()>0{meta.authors.first().name}else{""}
  let title=meta.title
  let single=1.8pt
  let double=15.6pt
  let members=get("committee_members")
  let lines(x)=if has(x){str(x).split("\n").filter(s=>s!="")}else{()}
  let group(c)={block(above:0pt,below:0pt,breakable:false,c)}
  let member-row(s)={
    let parts=s.split("|")
    parts.first()
    if parts.len()>1{
      linebreak()
      parts.slice(1).join(" | ")
    }
  }
  let full=has(at("body")) or has(at("abstract")) or has(at("bibliography")) or has(at("appendix")) or has(at("acknowledgements")) or has(at("dedication"))
  set document(title:if has(title){title}else{doc-kind},author:if has(name){(name,)}else{()})
  set page(paper:"us-letter",margin:(left:1.5in,right:1in,top:1in,bottom:1in),header:none,footer:none)
  set text(font:latin-serif,size:12pt,lang:"en",top-edge:12pt,bottom-edge:0pt)
  set par(first-line-indent:0pt,leading:single,spacing:single,justify:false)
  {
    set align(center)
    set block(above:0pt,below:0pt)
    group({
      set par(leading:double,spacing:double)
      upper(title)
      if has(name){parbreak();[By];parbreak();upper(name)}
    })
    if visible and has(get("previous_degrees")){
      v(15.6pt)
      for (i,row) in lines(get("previous_degrees")).enumerate(){
        if i>0{linebreak()}
        row
      }
    }
    v(15.6pt)
    doc-kind
    v(15.6pt)
    group([presented in partial fulfillment of the requirements #linebreak() for the degree of])
    v(15.6pt)
    group({
      get("degree_name",d:"")
      if has(get("major")){if has(get("degree_name")){linebreak()};[in #get("major")]}
    })
    v(15.6pt)
    group([The University of Montana #linebreak() Missoula, MT])
    if has(get("graduation_date")){v(15.6pt);get("graduation_date")}
    if visible and (has(get("chair")) or has(members) or has(get("dean"))){
      v(15.6pt)
      [Approved by:]
      if has(get("dean")){
        v(15.6pt)
        group([#get("dean") #linebreak() Graduate School Dean])
      }
      if has(get("chair")){
        v(15.6pt)
        group({
          [#get("chair"), Chair]
          if has(get("chair_department")){linebreak();get("chair_department")}
        })
      }
      if has(get("cochair")){
        v(15.6pt)
        group({
          [#get("cochair"), Co-Chair]
          if has(get("cochair_department")){linebreak();get("cochair_department")}
        })
      }
      for row in lines(members){
        v(15.6pt)
        group(member-row(row))
      }
    }
  }
  if full{
    pagebreak(weak:true)
    set page(numbering:"i",footer:context{align(center,counter(page).display("i"))},footer-descent:21.4pt)
    set heading(numbering:none,outlined:false)
    show heading:set text(size:12pt,weight:"bold")
    show heading:set align(center)
    show heading:set block(above:0pt,below:double,sticky:true)
    if visible and kind=="dissertation" and has(get("copyright_year")){
      align(center+horizon,{
        [© COPYRIGHT]
        v(15.6pt)
        [by]
        v(15.6pt)
        name
        v(15.6pt)
        get("copyright_year")
        v(15.6pt)
        [All Rights Reserved]
      })
      pagebreak(weak:true)
    }
    if has(at("abstract")){
      set par(leading:single,spacing:single,first-line-indent:0pt)
      let abstract-name=get("abstract_name")
      grid(columns:(1.1fr,1fr),gutter:8pt,align:(left+top,right+top),
        [#(if visible{((if has(abstract-name){abstract-name}else{name}),get("degree_short"),get("graduation_date")).filter(has).join(", ")}else{((get("degree_short"),get("graduation_date")).filter(has).join(", "))})],
        get("major"))
      v(13.8pt)
      title
      if visible and has(get("chair")){v(13.8pt);[Chairperson: #get("chair")]}
      if visible and has(get("cochair")){v(13.8pt);[Co-Chairperson: #get("cochair")]}
      v(13.8pt)
      {
        set par(first-line-indent:(amount:6pt,all:true),spacing:4.8pt,leading:single)
        at("abstract")
      }
      pagebreak(weak:true)
    }
    let front(name,c)={
      heading(name)
      c
      pagebreak(weak:true)
    }
    if visible and has(at("dedication")){front([Dedication],at("dedication"))}
    if visible and has(at("acknowledgements")){front([Acknowledgments],at("acknowledgements"))}
    if has(at("preface")){front([Preface],at("preface"))}
    context{
      if query(heading.where(outlined:true)).len()>0{front([Table of Contents],outline(title:none,depth:3))}
      if query(figure.where(kind:table)).len()>0{front([List of Tables],outline(title:none,target:figure.where(kind:table)))}
      if query(figure.where(kind:image)).len()>0{front([List of Figures],outline(title:none,target:figure.where(kind:image)))}
    }
    if has(at("abbreviations")){front([List of Abbreviations],at("abbreviations"))}
    counter(page).update(1)
  }
  set page(numbering:if full{"1"}else{none},footer:if full{context{align(center,counter(page).display("1"))}}else{none},footer-descent:21.4pt)
  show:oni-academic-defaults
  set text(font:latin-serif,size:12pt,lang:"en",top-edge:12pt,bottom-edge:0pt)
  set par(leading:double,spacing:double,first-line-indent:(amount:.5in,all:true),justify:false)
  set heading(numbering:if get("headings",d:"plain")=="numbered"{"1.1"}else{none},outlined:true)
  show heading:set text(weight:"bold",size:12pt)
  show heading:set block(above:double+6pt,below:double,sticky:true)
  show heading:set par(first-line-indent:0pt)
  show heading.where(level:1):h=>{pagebreak(weak:true);align(center,h)}
  show quote.where(block:true):set par(leading:single,spacing:single,first-line-indent:0pt)
  show quote.where(block:true):set block(inset:(left:.5in))
  set figure(numbering:"1",gap:8pt)
  show figure:set block(above:double,below:double)
  show figure.caption:set text(size:12pt)
  show figure.caption:set par(leading:single,spacing:single,first-line-indent:0pt)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:image):set figure.caption(position:bottom)
  show table:set text(size:12pt)
  show table:set par(leading:single,spacing:single,first-line-indent:0pt)
  set table(inset:(x:4pt,top:4pt,bottom:7pt),align:left+top)
  show footnote.entry:set text(size:10pt)
  show footnote.entry:set par(leading:3.8pt,spacing:3.8pt,first-line-indent:0pt)
  counter(heading).update(0)
  at("body")
  if has(at("bibliography")){
    heading(numbering:none,[References])
    set par(leading:single,spacing:13.8pt,first-line-indent:0pt)
    render-bib(at("bibliography"),hanging-indent:.5in,leading:single,entry-spacing:13.8pt)
  }
  if has(at("appendix")){
    pagebreak(weak:true)
    counter(heading).update(0)
    counter(figure.where(kind:table)).update(0)
    counter(figure.where(kind:image)).update(0)
    counter(math.equation).update(0)
    set heading(numbering:(..ns)=>if ns.pos().len()==1{[Appendix #numbering("A",ns.pos().first())]}else{numbering("A.1",..ns.pos())},supplement:[Appendix])
    set figure(numbering:n=>[#counter(heading).display("A")-#n])
    set math.equation(numbering:n=>[(#counter(heading).display("A")-#n)])
    at("appendix")
  }
}
