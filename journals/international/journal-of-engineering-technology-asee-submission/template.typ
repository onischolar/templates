#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:),slots: (:)) = {
  show: oni-academic-defaults
  let s(k)=slots.at(k,default:none)
  let g(k,d:"")=meta.at(k,default:d)
  let has(v)=v not in (none,"",[],[ ],())
  let present(k)=has(s(k))
  let mode=g("document_part",d:"main")
  let named=not meta.is_blind
  let people=if named{meta.authors}else{()}
  set document(title:meta.title,author:people.map(a=>a.name))
  set page(paper:"us-letter",margin:1in,numbering:if g("page_numbers",d:false){"1"}else{none},number-align:bottom+center)
  set text(font:latin-serif,size:12pt,lang:"en",region:"US",top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:0.5in,all:true),leading:15.6pt,spacing:15.6pt,justify:false)
  set heading(numbering:none)
  show heading:set text(size:12pt,weight:"bold")
  show heading:set par(first-line-indent:0pt)
  show heading:set block(width:100%,above:27.6pt,below:15.6pt,sticky:true)
  show heading.where(level:2):set text(style:"italic",weight:"bold")
  show heading.where(level:3):set text(style:"italic",weight:"regular")
  show heading.where(level:4):set text(style:"italic",weight:"regular")
  show heading.where(level:5):set text(style:"italic",weight:"regular")
  set figure(gap:8pt)
  show figure.where(kind:table):set figure.caption(position:top,separator:[. ])
  show figure.where(kind:image):set figure.caption(position:bottom,separator:[. ])
  show figure.caption:set text(weight:"bold",size:12pt)
  show figure.caption:set par(first-line-indent:0pt,leading:15.6pt,spacing:15.6pt)
  show figure:set block(above:15.6pt,below:15.6pt)
  set table(align:left+top,inset:4pt)
  show table.cell:set par(first-line-indent:0pt,leading:15.6pt,spacing:15.6pt)
  set footnote.entry(clearance:12pt,gap:4pt)
  show footnote.entry:set text(size:12pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:15.6pt,spacing:15.6pt)
  set math.equation(numbering:"(1)")
  let title()=if has(meta.title){block(width:100%,sticky:true,below:20pt,align(center,text(size:14pt,weight:"bold",meta.title)))}
  let section(t,k)=if present(k){heading(t);s(k);parbreak()}
  let identity()=if named{
    set par(first-line-indent:0pt)
    for a in people {
      block(width:100%,[
        #strong(a.name)#if a.at("corresponding",default:false){[ (Corresponding author)]}
        #for u in a.at("affiliation_list",default:()){
          let n=if has(u.at("name_en",default:"")){u.name_en}else{u.at("name",default:"")}
          if has(n){linebreak();n}
        }
        #for v in (a.at("address",default:""),a.at("phone",default:""),a.at("email",default:""),a.at("orcid",default:""),a.at("note",default:""),a.at("present_address",default:"")){
          if has(v){linebreak();v}
        }
      ])
    }
    if present("contact-details"){s("contact-details");parbreak()}
    if has(g("submission_date")){block([Submission date: #g("submission_date")])}
  }
  let refs()=if present("bibliography"){heading[References];render-bib(s("bibliography"),size:12pt,leading:15.6pt,entry-spacing:15.6pt,hanging-indent:0.5in)}
  let appendix()=if present("appendix"){
    let material=s("appendix")
    let pieces=if material.has("children"){material.children}else{(material,)}
    let cuts=range(pieces.len()).filter(i=>pieces.at(i).func()==heading and pieces.at(i).at("depth",default:1)==1)
    for i in range(calc.max(1,cuts.len())){
      let start=if i==0{0}else{cuts.at(i)}
      let end=if cuts.len()>0{cuts.at(i+1,default:pieces.len())}else{pieces.len()}
      {
        for c in (figure.where(kind:image),figure.where(kind:table),math.equation){counter(c).update(0)}
        set figure(numbering:n=>numbering("A1",i+1,n))
        set math.equation(numbering:n=>[(#numbering("A1",i+1,n))])
        set heading(supplement:[Appendix],numbering:(..n)=>numbering("A",i+1)+if n.pos().len()>1{"."+n.pos().slice(1).map(str).join(".")}else{""})
        show heading.where(level:1):h=>block(width:100%,above:27.6pt,below:15.6pt,sticky:true,strong([Appendix #numbering("A",i+1). #h.body]))
        if cuts.len()==0{heading(level:1)[Appendix]}
        pieces.slice(start,end).join()
      }
    }
  }
  if mode=="title"{title();identity();return}
  if mode=="complete"{title();identity();pagebreak(weak:true)}
  set par.line(numbering:"1",numbering-scope:"document") if g("line_numbers",d:true)
  title()
  if mode!="complete" and named {identity()}
  section("Abstract","abstract")
  if meta.keywords_list.len()>0{block([*Keywords:* #meta.keywords_list.join(", ")])}
  s("body")
  s("figures")
  s("tables")
  appendix()
  if named{section("Acknowledgment","acknowledgements")}
  refs()
  section("Supplementary material","supplementary")
}
