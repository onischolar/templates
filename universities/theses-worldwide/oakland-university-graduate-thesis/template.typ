#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  let get(k,d:"")=meta.at(k,default:d)
  let at(k)=slots.at(k,default:none)
  let has(x)=x not in (none,"",[],[ ],())
  let name=if not meta.is_blind and meta.authors.len()>0{meta.authors.first().name}else{""}
  let doc=get("document_kind",d:"thesis")=="dissertation"
  let type-name=if doc{"dissertation"}else{"thesis"}
  let lead=15.6pt
  let single=1.8pt
  let full= (
    has(at("body")) or has(at("abstract")) or has(at("bibliography")) or has(at("appendix"))
    or has(at("preface"))
    or has(at("abbreviations"))
    or has(at("symbols"))
    or has(at("nomenclature"))
    or has(at("glossary"))
    or has(at("endnotes"))
    or (not meta.is_blind and (has(at("dedication")) or has(at("acknowledgements"))))
  )
  let folio(fmt)=context align(center,counter(page).display(fmt))
  let chapter-word(n)=("ONE","TWO","THREE","FOUR","FIVE","SIX","SEVEN","EIGHT","NINE","TEN","ELEVEN","TWELVE","THIRTEEN","FOURTEEN","FIFTEEN","SIXTEEN","SEVENTEEN","EIGHTEEN","NINETEEN","TWENTY").at(calc.max(0,n - 1),default:str(n))
  let seq(c)=if c.has("children"){c.children.map(seq).flatten()}else{(c,)}
  let is-top(c)=c.func()==heading and {let l=c.fields().at("level",default:auto);if l==auto{c.fields().at("depth",default:1)==1}else{l==1}}
  let app-nodes=if has(at("appendix")){seq(at("appendix"))}else{()}
  let committee=get("committee").split("\n").filter(x=>x!="")
  set document(title:meta.title,author:if has(name){(name,)}else{()})
  set page(paper:"us-letter",margin:(left:1.5in,right:1in,top:1in,bottom:1.25in),header:none,footer:none)
  set text(font:latin-serif,size:12pt,lang:"en",top-edge:12pt,bottom-edge:0pt)
  set par(first-line-indent:0pt,leading:lead,spacing:lead,justify:false)
  {
    set align(center)
    {set par(leading:single,spacing:single);upper(meta.title)}
    if has(name){
      v(28pt)
      [by]
      if doc{v(lead)}else{linebreak()}
      upper(name)
    }
    v(if doc{42pt}else{28pt})
    {
      set par(leading:single,spacing:single)
      [A #type-name submitted in partial fulfillment of the]
      linebreak()
      [requirements for the degree of]
    }
    if has(get("degree_name")){
      v(28pt)
      upper(get("degree_name"))
    }
    if has(get("year")){
      v(if doc{28pt}else{41pt})
      get("year")
    }
    v(28pt)
    {
      set par(leading:single,spacing:single)
      [Oakland University]
      linebreak()
      [Rochester, Michigan]
    }
    if not meta.is_blind and committee.len()>0 {
      v(55pt)
      align(left,{
        set par(leading:single,spacing:single)
        [#if doc{"Doctoral"}else{"Thesis"} Advisory Committee:]
        v(lead)
        for member in committee{member;linebreak()}
      })
    }
  }
  if full{
    pagebreak(weak:true)
    set page(numbering:"i",footer:folio("i"),footer-descent:6pt)
    counter(page).update(2)
    align(center+horizon,{
      set par(leading:single,spacing:single)
      [#sym.copyright Copyright by #name, #get("year")]
      if get("rights",d:"reserved")=="reserved"{linebreak();[All rights reserved]}
    })
    pagebreak(weak:true)
    if not meta.is_blind and has(at("dedication")){
      align(center+horizon,emph(at("dedication")))
      pagebreak(weak:true)
    }
    set par(first-line-indent:(amount:.5in,all:true),leading:lead,spacing:lead,justify:false)
    let major(n,c,outlined:true)={
      pagebreak(weak:true)
      {
        show heading:set text(size:12pt,weight:"regular")
        show heading:set par(first-line-indent:0pt,leading:single)
        show heading.where(level:1):it=>block(width:100%,above:0pt,below:lead,sticky:true,align(center,it.body))
        heading(level:1,numbering:none,outlined:outlined,n)
      }
      c
    }
    if not meta.is_blind and has(at("acknowledgements")){major([ACKNOWLEDGEMENTS],at("acknowledgements"))}
    if has(at("preface")){major([PREFACE],at("preface"))}
    if has(at("abstract")){
      major([ABSTRACT],{
        {
          set align(center)
          set par(first-line-indent:0pt,leading:single,spacing:lead)
          upper(meta.title)
          v(lead)
          if has(name){[by];linebreak();name}
        }
        if not meta.is_blind and has(get("adviser")){v(22pt);[Adviser: #get("adviser")];parbreak()}
        at("abstract")
      })
    }
    let page-at(loc)=context {
      let anchor=query(<oakland-body-start>).first(default:none)
      let fmt=if anchor!=none and loc.page()>=anchor.location().page(){"1"}else{"i"}
      numbering(fmt,counter(page).at(loc).first())
    }
    let list-row(loc,c,indent:0pt)=block(width:100%,above:0pt,below:0pt,{
      set par(first-line-indent:0pt,leading:single,spacing:single)
      link(loc,grid(columns:(1fr,.4in),column-gutter:.7in,align:(left+top,right+bottom),
        pad(left:indent,c),page-at(loc)
      ))
    })
    let paged-list(n,rows)=context {
      set par(first-line-indent:0pt,leading:single,spacing:single)
      let used=0pt
      for row in rows{
        let h=measure(row,width:6in).height+lead
        if used>0pt and used+h>590pt{
          pagebreak(weak:true)
          align(center,[#n - Continued])
          v(lead)
          used=0pt
        }
        row
        v(lead)
        used+=h
      }
    }
    major([TABLE OF CONTENTS],context {
      let rows=()
      for e in query(heading.where(outlined:true)).filter(e=>e.level<=3){
        let loc=e.location()
        let num=counter(heading).at(loc).first()
        let c=if e.level==1 and e.supplement==[Chapter] and e.numbering!=none{
          [CHAPTER #chapter-word(num) #linebreak() #upper(e.body)]
        }else if e.level==1 and e.supplement==[Appendix]{
          [APPENDIX #numbering("A",num) #e.body]
        }else{e.body}
        rows.push(list-row(loc,c,indent:if e.level==1{0pt}else{.25in*(e.level - 1)}))
      }
      paged-list([TABLE OF CONTENTS],rows)
    },outlined:false)
    for (k,n) in ((table,[LIST OF TABLES]),(image,[LIST OF FIGURES])){
      context{
        let target=figure.where(kind:k,outlined:true)
        if query(target).len()>0{
          major(n,context{
            let rows=()
            for e in query(target){
              let loc=e.location()
              let label=[#e.supplement #numbering(e.numbering,..counter(figure.where(kind:k)).at(loc))]
              let c=if e.caption==none{label}else{[#label. #e.caption.body]}
              rows.push(list-row(loc,c))
            }
            paged-list(n,rows)
          })
        }
      }
    }
    for (k,n) in (("abbreviations",[LIST OF ABBREVIATIONS]),("symbols",[LIST OF SYMBOLS]),("nomenclature",[NOMENCLATURE]),("glossary",[GLOSSARY])){
      if has(at(k)){major(n,{set par(first-line-indent:0pt,leading:single,spacing:lead);at(k)})}
    }
    pagebreak(weak:true)
    set page(numbering:"1",footer:folio("1"))
    counter(page).update(1)
    [#metadata(none)<oakland-body-start>]
    show:oni-academic-defaults.with(continued:(p,last)=>if p==0{none}else{
      context pad(bottom:4pt,align(left,[Table #counter(figure.where(kind:table)).display("1") - Continued]))
    })
    set par(first-line-indent:(amount:.5in,all:true),leading:lead,spacing:lead,justify:false)
    set heading(numbering:n=>[Chapter #chapter-word(n)])
    show heading.where(level:1):set heading(supplement:[Chapter])
    show heading.where(level:2):set heading(numbering:none)
    show heading.where(level:3):set heading(numbering:none)
    show heading.where(level:4):set heading(numbering:none)
    show heading.where(level:5):set heading(numbering:none)
    show heading.where(level:6):set heading(numbering:none)
    show heading:set text(size:12pt,weight:"regular")
    show heading:set par(first-line-indent:0pt,leading:single,spacing:lead)
    show heading:set block(width:100%,above:lead+4pt,below:lead,sticky:true)
    show heading.where(level:1):it=>block(width:100%,above:0pt,below:lead,sticky:true,align(center,[
      CHAPTER #context chapter-word(counter(heading).get().first())
      #parbreak()
      #upper(it.body)
    ]))
    show heading.where(level:2):set text(weight:"bold")
    show heading.where(level:3):set text(style:"italic",weight:"bold")
    show heading.where(level:4):it=>underline(it)
    show heading.where(level:5):set text(style:"italic")
    show heading.where(level:6):set text(size:12pt)
    show quote.where(block:true):set block(inset:(left:.5in))
    show quote.where(block:true):set par(first-line-indent:0pt,leading:single,spacing:lead)
    set figure(numbering:"1",gap:6pt)
    show figure:set block(above:lead,below:lead)
    show figure.where(kind:table):set figure.caption(position:top)
    show figure.where(kind:image):set figure.caption(position:bottom)
    show figure.caption:set block(width:100%,below:4pt)
    show figure.caption:set par(first-line-indent:0pt,leading:single,spacing:single)
    show figure.caption:set align(left)
    set math.equation(numbering:"(1)")
    set table(inset:(x:4pt,y:4pt),align:left+top)
    show table:set par(first-line-indent:0pt,leading:single,spacing:single)
    show table.cell:set text(size:10pt)
    show footnote.entry:set text(size:10pt)
    show footnote.entry:set par(first-line-indent:0pt,leading:single,spacing:single)
    counter(heading).update(0)
    let page-for-long-table(node)=context{
      if node.func()==figure and node.body.func()==table and oni-exceeds-page(node,columns:1){pagebreak(weak:true)}
    }
    if has(at("body")){
      for node in seq(at("body")){
        if is-top(node){pagebreak(weak:true)}
        page-for-long-table(node)
        node
      }
    }
    if has(at("endnotes")){major([ENDNOTES],at("endnotes"))}
    if has(at("bibliography")){
      major([REFERENCES],{
        set par(first-line-indent:0pt,leading:single,spacing:lead)
        render-bib(at("bibliography"),hanging-indent:.5in,leading:single,entry-spacing:lead)
      })
    }
    if has(at("appendix")){
      pagebreak(weak:true)
      counter(heading).update(0)
      set heading(numbering:"A.",supplement:[Appendix])
      show heading.where(level:1):set heading(supplement:[Appendix])
      show heading.where(level:1):it=>block(width:100%,above:0pt,below:lead,sticky:true,align(center,[
        APPENDIX #context counter(heading).display("A")
        #parbreak()
        #upper(it.body)
      ]))
      if not app-nodes.any(is-top){heading(level:1,[Supplementary Material])}
      for node in app-nodes{
        if is-top(node){pagebreak(weak:true)}
        page-for-long-table(node)
        node
      }
    }
  }
}
