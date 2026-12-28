#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": oni-bib-default
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let s(k)=slots.at(k,default:[])
  let has(x)=x not in (none,"",[],[ ])
  let named=not meta.is_blind
  let authors=if named {meta.authors}else{()}
  let mode=meta.at("export_part",default:"manuscript")
  set document(title:meta.title,author:authors.map(a=>a.name))
  let serif=("Times",)+latin-serif
  let sans=("Arial",)+latin-sans
  set page(paper:"a4",margin:(inside:25mm,outside:20mm,top:21mm,bottom:22mm),columns:2,numbering:"1",number-align:right+top)
  set columns(gutter:5mm)
  set text(font:serif,size:10pt,lang:"en",region:"GB",top-edge:1em,bottom-edge:0pt)
  set par(justify:true,leading:2pt,spacing:2pt,first-line-indent:7.5mm)
  set heading(numbering:"1.1.")
  show heading:set text(font:sans,size:11pt,weight:"bold")
  show heading:set par(justify:false,first-line-indent:0pt)
  show heading:set block(above:12pt,below:9pt,sticky:true)
  show heading.where(level:2):set text(style:"italic",weight:"regular")
  show heading.where(level:3):set text(size:10pt,style:"italic",weight:"regular")
  show heading.where(level:4):set text(size:10pt,style:"italic",weight:"regular")
  show heading.where(level:5):set text(size:10pt,style:"italic",weight:"regular")
  show figure.where(kind:image):set figure(supplement:[Figure])
  show figure.where(kind:table):set figure(supplement:[Table])
  set figure.caption(separator:[: ])
  show figure.caption:set text(font:sans,size:8pt)
  show figure.caption:set par(first-line-indent:0pt,justify:false,leading:3pt)
  show figure.caption:set align(center)
  show figure.caption:set block(width:100%,above:5pt,below:5pt,sticky:true)
  show table:set text(size:9pt)
  set table(align:left+top,inset:4pt)
  set math.equation(numbering:n=>[(#n)],supplement:[])
  show math.equation.where(block:true):set block(above:2pt,below:2pt)
  show footnote.entry:set text(size:8pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:3pt,spacing:3pt)
  let field(title,key,numbered:false)=if has(s(key)){
    heading(numbering:if numbered{"1.1."}else{none},title)
    s(key)
  }
  let correspondence()=if named{
    let details=meta.at("correspondence_details",default:"")
    let persons=authors.filter(a=>a.at("corresponding",default:false) and has(a.at("email",default:"")))
    if persons.len()>0 or has(details) {
      block(width:100%,text(size:8pt,[Correspondence: #persons.map(a=>a.name).join(", ")#footnote(numbering:"*",{ if persons.len()>0 { persons.map(a=>a.email).join("; ") }; if has(details){parbreak();details} })]))
    }
  }
  if mode=="supplement" {
    place(top,scope:"parent",float:true,block(width:100%,sticky:true,text(font:("Helvetica",)+latin-sans,size:12pt,weight:"bold",[Supplementary information: #meta.title])))
    show figure.where(kind:table):set figure(numbering:"S1")
    show figure.where(kind:image):set figure(numbering:"S1")
    set math.equation(numbering:n=>[(S#n)])
    s("supplementary")
  }else{
    place(top,scope:"parent",float:true,{
      set text(font:sans,size:9pt)
      set par(justify:false,first-line-indent:0pt,leading:3pt,spacing:5pt)
      block(inset:(left:15mm),width:100%,{
        text(font:("Helvetica",)+latin-sans,size:12pt,weight:"bold",upper(meta.title))
        if authors.len()>0 {
          v(9pt)
          let aff=authors.map(a=>a.at("affiliation",default:"")).filter(a=>has(a)).dedup()
          text(size:10pt,authors.map(a=>{
            let x=a.at("affiliation",default:"")
            [#a.name#if has(x){super(str(aff.position(y=>x==y)+1))}#if a.at("corresponding",default:false){super[\*]}]
          }).join(", ",last:" and "))
          parbreak()
          for (i,af) in aff.enumerate(){
            text(size:8pt,[#super(str(i+1)) #af]); parbreak()
          }
        }
        if has(s("abstract")) {v(6pt);text(size:8pt,s("abstract"));parbreak()}
        if meta.keywords_list.len()>0 {[*Keywords:* #meta.keywords_list.join(", ")]}
      })
      v(9pt)
    })
    correspondence()
    field([Introduction],"introduction",numbered:true)
    s("body")
    field([Conclusion],"conclusion",numbered:true)
    field([SYMBOLS],"abbreviations")
    if named {field([Acknowledgement],"acknowledgements");field([Funding],"funding");field([Conflict of interest],"competing-interests")}
    if has(s("bib_manual")) or slots.at("bib_entries",default:()).len()>0{
      heading(numbering:none,[REFERENCES])
      set text(size:9pt)
      set par(justify:false,first-line-indent:0pt,leading:2pt,spacing:3pt)
      s("bib_manual")
      oni-bib-default(entries:slots.at("bib_entries",default:()),mode:"grid",leading:2pt,entry-spacing:3pt)
    }
    if has(s("appendix")) {
      set text(font:serif,size:10pt)
      counter(heading).update(0)
      set heading(numbering:(..n)=>[Appendix #numbering("A.1",..n.pos())])
      show heading.where(level:1):it=>{
        counter(figure.where(kind:image)).update(0)
        counter(figure.where(kind:table)).update(0)
        counter(math.equation).update(0)
        it
      }
      let nr(n)=[#numbering("A",calc.max(counter(heading).get().first(),1)).#n]
      show figure.where(kind:image):set figure(numbering:nr)
      show figure.where(kind:table):set figure(numbering:nr)
      set math.equation(numbering:n=>[(#nr(n))])
      s("appendix")
    }
    if has(s("supplementary")) {block(width:100%,[Supplementary information is submitted separately. Select "Supplementary information" under Export part to export this material.])}
  }
}
