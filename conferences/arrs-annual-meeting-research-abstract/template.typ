#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:),slots: (:))={
  show: oni-academic-defaults
  show: oni-figures
  let s(k)=slots.at(k,default:none)
  let g(k,d:"")=meta.at(k,default:d)
  let has(v)=v not in (none,"",[],[ ],())
  let named=not meta.is_blind
  let authors=if named{meta.authors}else{()}
  let output=g("output",d:"complete")
  let complete=output=="complete"
  set document(title:meta.title,author:authors.map(a=>a.name),keywords:meta.keywords_list)
  set page(paper:"us-letter",margin:1in,numbering:none)
  set text(font:latin-serif,size:12pt,lang:meta.lang_code,top-edge:1em,bottom-edge:0pt)
  set par(leading:1.8pt,spacing:7pt,first-line-indent:0pt,justify:false)
  set heading(numbering:none)
  show heading:set text(size:13pt,weight:"bold")
  show heading:set block(above:12pt,below:6pt,sticky:true)
  show heading.where(level:2):set text(size:12pt)
  show heading.where(level:3):set text(size:12pt,style:"italic")
  show heading.where(level:4).or(heading.where(level:5),heading.where(level:6)):set text(size:11pt,weight:"regular",style:"italic")
  set figure(gap:6pt)
  show figure.caption:set block(width:100%,sticky:true)
  show figure.caption.where(position:top):set block(below:5pt)
  show figure.caption:set text(size:11pt)
  set table(align:left+top,inset:4pt)
  show table.cell:set par(leading:1.8pt,spacing:4pt)
  let notice(c)=block(width:100%,above:6pt,below:6pt,text(size:11pt,style:"italic",c))
  let section(k,l)=if has(s(k)){heading(l);s(k);parbreak()}
  let field(l,v)=if has(v){block(width:100%)[#strong(l) #v]}
  let bib()=if has(s("bibliography")) or has(s("bib_manual")){
    heading[References]
    if has(s("bibliography")){render-bib(s("bibliography"),size:12pt,leading:1.8pt,entry-spacing:4pt,hanging-indent:.5in)}
    else{s("bib_manual")}
  }
  let affils(a)=a.at("affiliation_list",default:()).map(u=>u.name).filter(has).dedup()
  let identities()=if named{
    for a in authors{
      block(strong(a.name))
      let units=affils(a)
      if units.len()>0{block(units.join("; "))}
      for v in (a.at("degree",default:""),a.at("address",default:""),a.at("email",default:""),a.at("phone",default:"")){if has(v){block(v)}}
    }
    field("Presenting author:",g("presenter"))
  }
  let appendices()=if has(s("appendix")){
    let material=s("appendix")
    let pieces=material.at("children",default:(material,))
    let cuts=range(pieces.len()).filter(i=>pieces.at(i).func()==heading and pieces.at(i).at("depth",default:1)==1)
    for i in range(calc.max(1,cuts.len())){
      let letter=numbering("A",i+1)
      let start=if i==0{0}else{cuts.at(i)}
      let end=if cuts.len()>0{cuts.at(i+1,default:pieces.len())}else{pieces.len()}
      counter(figure.where(kind:table)).update(0)
      counter(figure.where(kind:image)).update(0)
      counter(math.equation).update(0)
      {
        set figure(numbering:n=>numbering("A.1",i+1,n))
        set math.equation(numbering:n=>[(#numbering("A.1",i+1,n))])
        set heading(supplement:[Appendix],numbering:(..n)=>if n.pos().len()==1{letter}else{letter+"."+n.pos().slice(1).map(str).join(".")})
        show heading.where(level:1):h=>block(width:100%,above:12pt,below:6pt,sticky:true,strong([Appendix #letter#if h.body!=[Appendix]{[. #h.body]}]))
        if cuts.len()==0{heading(level:1)[Appendix]}
        pieces.slice(start,end).join()
      }
    }
  }
  let extras()={
    if named{section("funding","Funding");section("acknowledgements","Acknowledgements");section("competing-interests","Disclosures")}
    else{section("competing-interests-blind","Disclosures")}
    section("tables","Tables")
    section("figures","Figures")
    appendices()
    section("supplementary","Supplementary material")
  }
  if has(meta.title){block(width:100%,below:10pt,sticky:true,text(size:14pt,meta.title))}
  let category=(oral:"Oral presentation",scientific:"Scientific online poster",educational:"Educational online poster")
  notice([ARRS Annual Meeting — checking copy for online submission, not an uploaded PDF. Abstract text: maximum 3,100 characters including spaces and punctuation. Use paragraph format, not bullets or numbered lines. Spell out abbreviations at first mention.])
  field("Presentation category:",category.at(g("category",d:"oral"),default:category.oral))
  field("Subject category:",g("subject_category"))
  let plain(c)=if has(c){
    if complete{c}else{
      set list(marker:[],indent:0pt,body-indent:0pt)
      set enum(numbering:n=>[],indent:0pt,body-indent:0pt)
      show figure:f=>context{
        let kind=if f.kind==table{"Table"}else{"Figure"}
        let parts=oni-parts(f)
        let n=counter(figure.where(kind:f.kind)).at(f.location()).first()
        pdf.artifact([#metadata((number:n,title:if parts==none{none}else{parts.title}))])
        notice([#kind #n remains in the complete checking copy; this online abstract uses paragraph text.])
      }
      show table:t=>pdf.artifact(notice([This table remains in the complete checking copy; this online abstract uses paragraph text.]))
      c
    }
  }
  if has(s("abstract")){heading[Abstract];plain(s("abstract"))}
  if has(s("body")){plain(s("body"))}
  if meta.keywords_list.len()>0{field("Keywords for checking:",meta.keywords_list.join("; "))}
  if named{
    heading[Author information]
    identities()
    notice([Up to eight authors. Every author submits a disclosure form in the online submission system.])
  }
  if complete{bib();extras()}
  else if has(s("bibliography")) or has(s("bib_manual")) or ("figures","tables","appendix","supplementary").any(k=>has(s(k))) or named and ("funding","acknowledgements","competing-interests").any(k=>has(s(k))){notice([Additional material and references remain in Export → Complete checking copy.])}
}
