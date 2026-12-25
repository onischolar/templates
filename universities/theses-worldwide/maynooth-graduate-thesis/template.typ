#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta:(:),slots:(:))={
  show: oni-academic-defaults.with(table-align:center,continued:(p,last)=>if p>0{
    block(width:100%,inset:(bottom:5pt),align(center,[Table #counter(figure.where(kind:table)).display() (continued)]))
  })
  let filled(x)=x not in (none,"",[],[ ])
  let field(k,default:"")={
    let x=meta.at(k,default:default)
    if filled(x){x}else{default}
  }
  let part(k)=slots.at(k,default:[])
  let has(k)=filled(part(k))
  let seq(c)=if c.has("children"){c.children}else{(c,)}
  let major(c)=c.func()==heading and (c.fields().at("level",default:auto)==1 or (c.fields().at("level",default:auto)==auto and c.fields().at("depth",default:1)==1))
  let named=not meta.is_blind
  let names=if named{meta.authors.map(a=>a.name)}else{()}
  let author=names.join(", ")
  let doctor=field("degree_type",default:"doctoral")=="doctoral"
  let degree=field("degree",default:if doctor{"Doctor of Philosophy"}else{"Master by Research"})
  let leading=if field("line_spacing",default:"1.5")=="2"{15.6pt}else{8.7pt}
  let single=1.8pt
  let bib=part("bibliography")
  let refs=filled(bib) or slots.at("bib_manual",default:none)!=none or slots.at("bib_entries",default:()).len()>0
  let main=("introduction","body","conclusion","endnotes","appendix").any(has) or refs
  let full=main or ("declaration","abstract","dedication","acknowledgements","preface","abbreviations","symbols").any(has)
  let jump()=pagebreak(weak:true)
  let school-title(c,listed:true)=heading(level:1,numbering:none,outlined:listed,bookmarked:true,c)
  set document(title:meta.title,author:names,keywords:meta.at("keywords",default:()))
  set text(font:latin-serif,size:12pt,fill:black,lang:"en",top-edge:1em,bottom-edge:0pt)
  set par(leading:leading,spacing:leading,first-line-indent:0pt,justify:false)
  show link:set text(fill:black)
  set page(paper:"a4",margin:(left:40mm,right:20mm,top:20mm,bottom:20mm),numbering:"1",footer-descent:6mm,footer:context align(center,move(dx:-10mm,counter(page).display("1"))))
  {
    set par(leading:single,spacing:single)
    align(center,{
      v(23mm)
      if filled(meta.title){text(weight:"bold",size:16pt,meta.title)}
      if filled(field("subtitle")){parbreak();text(weight:"bold",size:16pt,field("subtitle"))}
      if filled(field("volume")){v(8mm);field("volume")}
      if named and filled(author){
        v(15mm)
        author
        if filled(field("qualifications")){[, #field("qualifications")]}
      }
      if full or filled(field("degree")){
        v(15mm)
        [THESIS SUBMITTED FOR THE DEGREE OF]
        parbreak()
        upper(degree)
        v(10mm)
      }
      if not (full or filled(field("degree"))) and filled(meta.title){v(10mm)}
      [MAYNOOTH UNIVERSITY]
      if filled(field("department")){parbreak();upper(field("department"))}
      if filled(field("submission_date")){parbreak();field("submission_date")}
      if named and filled(field("head")){v(10mm);[Head of Department: #field("head")]}
      if named and filled(field("advisor")){v(8mm);[Supervisor: #field("advisor")]}
      if full{
        v(12mm)
        text(size:10pt,[This thesis has been prepared in accordance with the PhD regulations of Maynooth University and is subject to copyright. For more information see PhD Regulations (December 2022).])
      }
    })
  }
  if full{
    jump()
    show heading:set text(weight:"bold",size:12pt)
    show heading:it=>block(width:100%,above:leading,below:leading,sticky:true,align(center,{
      set par(leading:leading,spacing:leading,first-line-indent:0pt)
      it
    }))
    let toc(sel)={
      set par(leading:single,spacing:single,first-line-indent:0pt)
      show outline.entry:set block(above:2pt)
      outline(title:none,target:sel,depth:4,indent:18pt)
    }
    school-title([TABLE OF CONTENTS],listed:false)
    toc(heading.where(outlined:true))
    jump()
    let list(c,sel)=context if query(sel).len()>0{
      school-title(c)
      toc(sel)
      jump()
    }
    list([LIST OF TABLES],figure.where(kind:table,outlined:true))
    list([LIST OF FIGURES],figure.where(kind:image,outlined:true))
    let front(k,c)=if has(k){school-title(c);part(k);jump()}
    if named{
      front("declaration",[DECLARATION])
      front("dedication",[DEDICATION])
      front("acknowledgements",[ACKNOWLEDGEMENTS])
    }
    front("preface",[PREFACE])
    front("abbreviations",[LIST OF ABBREVIATIONS])
    front("symbols",[LIST OF SYMBOLS])
    front("abstract",[ABSTRACT])
    if main{
      set par(spacing:leading+12pt)
      counter(heading).update(0)
      set heading(numbering:"1.1",supplement:[Section])
      show heading.where(level:1):set heading(supplement:[Chapter])
      show heading:it=>block(width:100%,above:if it.level==1{leading}else{leading+12pt},below:leading,sticky:true,align(left,{
        set par(leading:leading,spacing:leading,first-line-indent:0pt)
        if it.numbering!=none{
          if it.level==1{[Chapter ]}
          context numbering(it.numbering,..counter(heading).at(it.location()))
          if it.level==1{[: ]}else{[ ]}
        }
        it.body
      }))
      set table(align:left+top)
      set figure(gap:8pt)
      show figure:set block(above:leading,below:leading)
      show table.cell:set par(leading:single,spacing:single,first-line-indent:0pt)
      show figure.caption:it=>block(width:100%,sticky:it.kind==table,align(left,{
        set par(leading:single,spacing:single,first-line-indent:0pt)
        it
      }))
      show quote.where(block:true):set block(inset:(left:36pt,right:36pt))
      show quote.where(block:true):set par(leading:single,spacing:single,first-line-indent:0pt)
      show footnote.entry:set par(leading:single,spacing:single,first-line-indent:0pt)
      let chapters(c)=for x in seq(c){
        if major(x){jump()}
        x
      }
      if has("introduction"){
        if not seq(part("introduction")).any(major){heading(level:1)[Introduction]}
        chapters(part("introduction"))
      }
      if has("body"){chapters(part("body"))}
      if has("conclusion"){
        jump()
        if not seq(part("conclusion")).any(major){heading(level:1)[Conclusion]}
        chapters(part("conclusion"))
      }
      if has("endnotes"){jump();school-title([NOTES]);part("endnotes")}
      if refs{
        jump()
        school-title([REFERENCES])
        render-bib(bib,size:12pt,leading:single,entry-spacing:leading,hanging-indent:36pt)
      }
      if has("appendix"){
        jump()
        counter(heading).update(0)
        set heading(numbering:"A.1",supplement:[Appendix])
        show heading.where(level:1):set heading(supplement:[Appendix])
        show heading.where(level:2):set heading(supplement:[Section])
        show heading.where(level:1):it=>block(width:100%,above:leading,below:leading,sticky:true,align(left,[
          Appendix #context numbering(it.numbering,..counter(heading).at(it.location())): #it.body
        ]))
        if not seq(part("appendix")).any(major){heading(level:1)[Supplementary Material]}
        chapters(part("appendix"))
      }
    }
  }
}
