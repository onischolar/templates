#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let s(k)=slots.at(k,default:none)
  let g(k,d:"")=meta.at(k,default:d)
  let has(v)=v not in (none,"",[],[ ],())
  let present(k)=has(s(k))
  let mode=g("document_part",d:"manuscript")
  let named=not meta.is_blind and mode in ("manuscript","title","supplement","review-copy")
  let people=if named{meta.authors}else{()}
  set document(title:meta.title,author:people.map(a=>a.name))
  set page(paper:"us-letter",margin:1in,numbering:"1",number-align:top+right)
  set text(font:latin-serif,size:12pt,lang:"en",region:"US",top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:.5in,all:false),leading:15.6pt,spacing:15.6pt,justify:false)
  set heading(numbering:"1.1.")
  show heading:set text(size:12pt,weight:"bold")
  show heading:set block(width:100%,above:23.6pt,below:15.6pt,sticky:true)
  show heading:set par(first-line-indent:0pt)
  show heading.where(level:1):h=>context {
    block(width:100%,above:23.6pt,below:15.6pt,sticky:true,strong([#if h.numbering!=none{[#numbering(h.numbering,..counter(heading).get()) ]}#upper(h.body)]))
  }
  show heading.where(level:2):set text(style:"normal",weight:"bold")
  show heading.where(level:3):set text(style:"italic",weight:"regular")
  show heading.where(level:4):set text(style:"italic",weight:"regular")
  show heading.where(level:5):set text(style:"italic",weight:"regular")
  set figure(gap:6pt)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.caption:set par(first-line-indent:0pt,leading:1.8pt,spacing:1.8pt)
  show figure:set block(above:10pt,below:10pt)
  set table(align:left+top,inset:4pt)
  show table:set text(size:12pt)
  show table.cell:set par(first-line-indent:0pt,leading:1.8pt,spacing:1.8pt)
  show footnote.entry:set text(size:12pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:15.6pt,spacing:15.6pt)
  show:oni-figures
  set math.equation(numbering:"(1)")
  let section(t,k)=if present(k){heading(numbering:none,t);s(k);parbreak()}
  let title(t:meta.title)=if has(t){block(width:100%,below:15.6pt,sticky:true,align(center,strong(t)))}
  let notice(en,zh,tw)=block(width:100%,above:6pt,below:6pt,text(style:"italic",if g("lang") in ("zh-TW","zh-HK","zh-Hant"){tw}else if meta.lang_code=="zh"{zh}else{en}))
  let refs()=if present("bibliography") or present("bib_manual"){
    heading(numbering:none)[REFERENCES]
    if present("bibliography"){render-bib(s("bibliography"),size:12pt,leading:15.6pt,entry-spacing:15.6pt,hanging-indent:.5in)}
    else{s("bib_manual")}
  }
  let appendix(material,online:false)={
    if not has(material){return}
    let pieces=if material.has("children"){material.children}else{(material,)}
    let cuts=range(pieces.len()).filter(i=>pieces.at(i).func()==heading and pieces.at(i).at("depth",default:1)==1)
    for i in range(calc.max(1,cuts.len())){
      if mode!="supplement" or i>0{pagebreak(weak:true)}
      let letter=numbering("A",i+1)
      let label-text=if online{[Online Appendix #letter]}else if cuts.len()>1{[Appendix #letter]}else{[Appendix]}
      let start=if i==0{0}else{cuts.at(i)}
      let end=if cuts.len()>0{cuts.at(i+1,default:pieces.len())}else{pieces.len()}
      counter(figure.where(kind:table)).update(0)
      counter(figure.where(kind:image)).update(0)
      counter(math.equation).update(0)
      {
        set figure(numbering:n=>numbering("A.1",i+1,n))
        set math.equation(numbering:n=>[(#numbering("A.1",i+1,n))])
        set heading(supplement:[Appendix],numbering:(..n)=>if n.pos().len()==1{if cuts.len()<=1 and not online{[]}else{letter}}else{letter+"."+n.pos().slice(1).map(str).join(".")})
        show heading.where(level:1):h=>block(width:100%,above:23.6pt,below:15.6pt,sticky:true,strong([#label-text#if h.body!=[Appendix]{[: #h.body]}]))
        if cuts.len()==0{heading(level:1)[Appendix]}
        pieces.slice(start,end).join()
      }
    }
  }
  let identity()=if named{
    set par(first-line-indent:0pt)
    for a in people{
      let units=a.at("affiliation_list",default:()).map(u=>if has(u.at("name_en",default:"")){u.name_en}else{u.at("name",default:"")}).filter(has).dedup()
      block([#strong(a.name)#if units.len()>0{[: #units.join("; ")]}#if a.at("corresponding",default:false){[ (Corresponding author)]}#for v in (a.at("email",default:""),a.at("orcid",default:""),a.at("address",default:""),a.at("present_address",default:"")){if has(v){[; #v]}}])
    }
    section("Contact details","contact-details")
    section("Author note","author-note")
  }
  let title-page()={
    title()
    identity()
  }
  let front()={
    title()
    section("Abstract","abstract")
    if meta.keywords_list.len()>0{block([*Keywords:* #meta.keywords_list.join(", ")])}
  }
  let required(t,k,safe,fallback:[])={
    let v=if named and present(k){s(k)}else{s(safe)}
    if has(v) or has(fallback){heading(numbering:none,t);if has(v){v}else{fallback};parbreak()}
  }
  if mode=="title"{title-page()}
  else if mode=="supplement"{title(t:[Supporting information]);title();identity();appendix(s("supplement"),online:true);refs()}
  else{
    if has(meta.title) or (named and (people.len()>0 or present("contact-details") or present("author-note"))){title-page()}
    if present("abstract") or meta.keywords_list.len()>0{
      if has(meta.title) or people.len()>0{pagebreak(weak:true)}
      section("Abstract","abstract")
      if meta.keywords_list.len()>0{block([*Keywords:* #meta.keywords_list.join(", ")])}
    }
    if present("body") or present("figures") or present("tables"){
      if has(meta.title) or people.len()>0 or present("abstract") or meta.keywords_list.len()>0{pagebreak(weak:true)}
    }
    if present("body") or present("figures") or present("tables"){
      
      counter(heading).update(0)
    }
    s("body");s("figures");s("tables")
    if named{
      section("Acknowledgements","acknowledgements")
      section("Author contributions","author-contributions")
      section("Ethics approval","ethics")
      section("AI disclosure","ai-declaration")
    }else{
      section("Ethics approval","ethics-blind")
      section("AI disclosure","ai-declaration-blind")
    }
    required("Competing interests","conflicts","conflicts-blind",fallback:if g("conflict_status")=="none"{[The author(s) declare none.]}else{[]})
    required("Funding statement","funding","funding-blind",fallback:if g("funding_status")=="none"{[This work received no specific funding.]}else{[]})
    required("Data availability statement","data-availability","data-availability-blind")
    appendix(s("appendix"))
    refs()
    if present("supplement"){
      if mode=="review-copy"{appendix(s("supplement"),online:true)}
      else{notice("Supporting information is submitted separately.","补充资料另交。","補充資料另交。")}
    }
  }
}
