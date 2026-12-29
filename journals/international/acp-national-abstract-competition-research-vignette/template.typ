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
  if has(meta.title){block(width:100%,below:10pt,sticky:true,text(size:16pt,weight:"bold",meta.title))}
  let category=g("category",d:"clinical")
  let categories=(basic:"Basic Research",clinical:"Clinical Research",quality:"Quality Improvement–Patient Safety",value:"High Value Care",wellbeing:"Physician Well-being and Professional Fulfillment",vignette:"Clinical Vignette")
  let groups=(student:"Medical student",resident:"Resident",early:"Early career physician / fellow-in-training")
  let active=if category=="vignette"{(("introduction","Introduction"),("case-report","Case description"),("discussion","Discussion"))}else{(("introduction","Introduction"),("methods","Methods"),("results","Results"),("conclusions","Conclusions"))}
  let all-fields=(("introduction","Introduction"),("methods","Methods"),("results","Results"),("conclusions","Conclusions"),("case-report","Case description"),("discussion","Discussion"))
  let used=active.map(x=>x.first())
  let other=all-fields.filter(x=>x.first() not in used and has(s(x.first())))
  let structured=active.any(x=>has(s(x.first())))
  let plain(c)=if has(c){
    if complete{c}else{
      show figure:f=>context{
        let kind=if f.kind==table{"Table"}else{"Figure"}
        let parts=oni-parts(f)
        let number=counter(figure.where(kind:f.kind)).at(f.location()).first()
        pdf.artifact([#metadata((number:number,title:if parts==none{none}else{parts.title}))])
        notice([#kind #number is not accepted in the text-only ACP abstract. It is retained in the complete checking copy.])
      }
      show table:t=>pdf.artifact(notice([This table is not accepted in the text-only ACP abstract. It is retained in the complete checking copy.]))
      c
    }
  }
  let part(k,l)=if has(s(k)){heading(l);plain(s(k));parbreak()}
  if named{identities()}
  notice([ACP National Abstract Competition — online checking copy. Abstract body up to 500 words, excluding title, author information and references. The submission system accepts text only.])
  field("Category:",categories.at(category,default:categories.clinical))
  field("Competition group:",groups.at(g("competition_group",d:"resident"),default:groups.resident))
  if structured{
    for (k,l) in active{part(k,l)}
    if complete{part("abstract","Other abstract text");part("body","Additional manuscript text")}
    else if has(s("abstract")) or has(s("body")){notice([Additional unstructured text remains in the complete checking copy.])}
  }else{
    part("abstract","Abstract")
    if has(s("body")){plain(s("body"))}
  }
  if complete{
    for (k,l) in other{part(k,l)}
  }else if other.len()>0{notice([Text for other abstract categories remains in the complete checking copy.])}
  if meta.keywords_list.len()>0{field("Keywords:",meta.keywords_list.join("; "))}
  bib()
  if complete{extras()}
  else if ("figures","tables","appendix","supplementary").any(k=>has(s(k))) or named and ("funding","acknowledgements","competing-interests").any(k=>has(s(k))){notice([Additional material remains under Export → Complete checking copy. The ACP competition portal does not accept figures or tables.])}
}
