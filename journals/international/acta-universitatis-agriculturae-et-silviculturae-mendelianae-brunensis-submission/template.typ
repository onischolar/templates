#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show: oni-academic-defaults
  let s(k)=slots.at(k,default:[])
  let has(v)=v not in (none,"",[],[ ])
  let mode=meta.at("export_part",default:"Manuscript")
  let authors=if meta.is_blind{()}else{meta.authors}
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:25mm,numbering:none)
  set text(font:("Times New Roman",)+latin-serif,size:12pt,top-edge:1em,bottom-edge:0pt,lang:meta.lang_code)
  set par(justify:false,first-line-indent:0pt,leading:1.8pt,spacing:7pt)
  set par.line(numbering:"1",numbering-scope:"document") if mode=="Manuscript" and meta.at("line_numbers",default:true)
  set heading(numbering:none)
  show heading:set text(size:12pt,weight:"bold")
  show heading:set block(sticky:true,above:12pt,below:7pt)
  show heading.where(level:2):set text(style:"italic")
  show heading.where(level:3):set text(weight:"regular",style:"italic")
  show figure.where(kind:image):set figure(supplement:[Fig.],numbering:"1")
  show figure.where(kind:table):set figure(supplement:[Tab.],numbering:"I")
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.caption:set figure.caption(separator:[. ])
  show figure.caption:set par(first-line-indent:0pt,justify:false,leading:1.8pt)
  show figure.caption:set align(left)
  show figure.caption:set block(width:100%,sticky:true,above:6pt,below:6pt)
  show figure:set block(above:8pt,below:8pt)
  set table(align:left+top,stroke:.5pt)
  show table.cell:set par(first-line-indent:0pt,justify:false,leading:1.8pt)
  set math.equation(numbering:"(1)")
  show footnote.entry:set text(size:12pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:1.8pt)
  let field(n,b)=if has(b){heading(level:1,numbering:none,n);b}
  let addresses()={
    if authors.len()>0{
      authors.map(a=>a.name).join(", ")
      parbreak()
      for a in authors{
        let af=a.at("affiliation",default:"")
        let em=a.at("email",default:"")
        let orcid=a.at("orcid",default:"")
        if has(af) or has(em) or (mode=="Cover letter" and has(orcid)){
          [#a.name#if has(af){[, #af]}#if has(em){[, e-mail: #em]}#if mode=="Cover letter" and has(orcid){[, ORCID: #orcid]}]
          parbreak()
        }
      }
    }
  }
  block(above:0pt,below:12pt,sticky:true,text(weight:"bold",meta.title))
  addresses()
  if mode=="Cover letter"{
    field([Cover letter],s("cover-letter"))
  }else{
    field([Abstract],s("abstract"))
    if meta.keywords_list.len()>0{
      parbreak()
      [*Keywords:* #meta.keywords_list.map(lower).join(", ")]
    }
    field([Introduction],s("introduction"))
    s("body")
    field([Conclusion],s("conclusion"))
    s("figures")
    s("tables")
    s("figure-legends")
    if has(s("appendix")){
      counter(heading).update(0)
      set heading(numbering:"A.1",supplement:[Appendix])
      show heading.where(level:1):h=>block(width:100%,sticky:true,above:12pt,below:7pt,[
        #h.supplement #context numbering(h.numbering,..counter(heading).at(h.location())): #h.body
      ])
      let ns(n)=[#numbering("A",counter(heading).get().first()).#n]
      let nt(n)=[#numbering("A",counter(heading).get().first()).#numbering("I",n)]
      show figure.where(kind:image):set figure(numbering:ns)
      show figure.where(kind:table):set figure(numbering:nt)
      set math.equation(numbering:n=>[(#ns(n))])
      show heading.where(level:1):h=>{
        counter(figure.where(kind:image)).update(0)
        counter(figure.where(kind:table)).update(0)
        counter(math.equation).update(0)
        h
      }
      s("appendix")
    }
    if not meta.is_blind{
      field([Acknowledgement],s("acknowledgements"))
      field([Funding],s("funding"))
      field([Author note],s("author-note"))
    }
    field([Conflict of interest],s("competing-interests"))
    field([Ethics],s("ethics-statement"))
    field([Data availability],s("data-availability"))
    if has(s("bibliography")) or has(slots.at("bib_manual",default:none)){
      heading(numbering:none,[References])
      let manual=slots.at("bib_manual",default:none)
      if has(s("bibliography")){render-bib(s("bibliography"),size:12pt,leading:1.8pt,entry-spacing:7pt)}else if has(manual){manual}
    }
    if not meta.is_blind and has(s("cover-letter")){block(above:8pt)[The cover letter is available from Export part → Cover letter.]}
  }
}
