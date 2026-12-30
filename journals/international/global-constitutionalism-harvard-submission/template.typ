#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show: oni-academic-defaults
  let s(k)=slots.at(k,default:none)
  let g(k,d:"")=meta.at(k,default:d)
  let has(x)=x not in (none,"",[],[ ])
  let available(k)=has(s(k))
  let mode=g("document_part",d:"manuscript")
  let named=not meta.is_blind
  let people=if named{meta.authors}else{()}
  set document(title:meta.title,author:people.map(a=>a.name))
  set page(paper:"a4",margin:1in,numbering:"1",number-align:top+right)
  set text(font:("Times New Roman",)+latin-serif,size:12pt,lang:meta.lang_code,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:.5in,all:true),leading:8.7pt,spacing:8.7pt)
  set heading(numbering:(..nums)=>if nums.pos().len()==1{numbering("I.",nums.pos().first())}else{[]})
  show heading:set text(size:12pt,weight:"bold")
  show heading:set par(first-line-indent:0pt)
  show heading:set block(width:100%,above:12pt,below:8.7pt,sticky:true)
  show heading.where(level:2):set text(style:"italic")
  show heading.where(level:3):h=>[#emph(h.body). ]
  show heading.where(level:4):set heading(numbering:none)
  show heading.where(level:5):set heading(numbering:none)
  set math.equation(numbering:"(1)",number-align:right)
  set figure(gap:6pt)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.caption:set par(first-line-indent:0pt,leading:8.7pt,spacing:8.7pt)
  show figure.caption:set block(width:100%,sticky:true)
  set table(align:left+top,inset:4pt)
  show table.cell:set par(first-line-indent:0pt,leading:1.8pt,spacing:1.8pt)
  show footnote.entry:set text(size:10pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:1.5pt,spacing:1.5pt)
  show raw.where(block:true):oni-raw-block
  let title(t:meta.title)=if has(t){block(width:100%,sticky:true,below:8.7pt,align(center,strong(t)))}
  let sect(t,k)=if available(k){heading(numbering:none,t);s(k);parbreak()}
  let notice(c)=block(width:100%,above:8pt,below:8pt,text(size:10pt,style:"italic",c))
  let ident()=if named{
    set par(first-line-indent:0pt)
    for a in people{
      block(width:100%,sticky:true,[#strong(a.name)#if has(a.at("present_address",default:"")){footnote([Present address: #a.present_address])}])
      let units=a.at("affiliation_list",default:()).map(u=>u.at("name",default:"")).filter(has).dedup()
      if units.len()>0{block(units.join("; "))}
      for (lab,v) in (("Mailing address",a.at("address",default:"")),("Email",a.at("email",default:"")),("ORCID",a.at("orcid",default:""))){if has(v){block([#lab: #v])}}
      if a.at("corresponding",default:false){block([Corresponding author])}
    }
    sect("Author note","author-note");sect("Present address details","present-address")
  }
  let conflicts()={
    let k=if named{"conflicts"}else{"conflicts-blind"}
    if available(k){sect("Competing interests",k)}
    else if named and g("conflict_status")=="none"{heading(numbering:none)[Competing interests];[The author(s) declare none.]}
  }
  let declarations()={
    let suffix=if named{""}else{"-blind"}
    if named and available("acknowledgements"){heading[Acknowledgements];s("acknowledgements");parbreak()}
    conflicts()
    for (lab,k) in (("Ethics approval","ethics"),("Consent","consent"),("Data availability","data-availability")){sect(lab,k+suffix)}
    if named{for (lab,k) in (("Financial support","funding"),("Author contributions","author-contributions"),("Permissions","permissions")){sect(lab,k)}}
  }
  let titlepage()={title();ident();conflicts()}
  let abs()={
    sect("Abstract","abstract")
    if meta.keywords_list.len()>0{block(width:100%,above:6pt,below:8.7pt,[#emph[Keywords:] #meta.keywords_list.sorted(key:k=>lower(k)).join("; ")])}
  
  }
  let body-flow()={
    let b=s("body")
    let ai=if named{"ai-methods"}else{"ai-methods-blind"}
    let pieces=if has(b){b.at("children",default:(b,))}else{()}
    let i=pieces.position(p=>p.func()==heading and p.at("depth",default:1)==1 and p.body in ([Method],[Methods],[Methodology],[Materials and Methods],[Research Methods]))
    if not available(ai){b}
    else if i==none{b;sect("AI use in research",ai)}
    else{pieces.slice(0,i+1).join();heading(level:2,numbering:none)[AI use in research];s(ai);pieces.slice(i+1).join()}
  }
  let refs()=if available("bibliography") or available("bib_manual"){
    heading(numbering:none)[References]
    if available("bibliography"){render-bib(s("bibliography"),size:12pt,leading:8.7pt,entry-spacing:8.7pt,hanging-indent:.5in)}else{s("bib_manual")}
  }
  let appendix()=if available("appendix"){
    let material=s("appendix")
    let pieces=material.at("children",default:(material,))
    let cuts=range(pieces.len()).filter(i=>pieces.at(i).func()==heading and pieces.at(i).at("depth",default:1)==1)
    for i in range(calc.max(1,cuts.len())){
      pagebreak(weak:true)
      let letter=numbering("A",i+1)
      let start=if i==0{0}else{cuts.at(i)}
      let stop=cuts.at(i+1,default:pieces.len())
      for c in (figure.where(kind:image),figure.where(kind:table),math.equation,heading){counter(c).update(0)}
      {
        set figure(numbering:n=>[#letter#n])
        set math.equation(numbering:n=>[(#letter#n)])
        set heading(supplement:[Appendix],numbering:(..n)=>if n.pos().len()==1{letter}else{letter+"."+n.pos().slice(1).map(str).join(".")})
        show heading.where(level:1):h=>block(width:100%,sticky:true,above:12pt,below:8.7pt,strong([Appendix #letter#if has(h.body) and h.body!=[Appendix]{[. #h.body]}]))
        if cuts.len()==0{heading[Appendix]}
        pieces.slice(start,stop).join()
      }
    }
  }
  if mode=="title"{titlepage()}
  else if mode=="cover"{if named{title();ident();sect("Cover letter","cover-letter");sect("AI-assisted editing","ai-declaration")}}
  else if mode=="supplement"{title(t:[Supplementary material]);title();if available("supplement"){s("supplement")}else{s("body")};refs()}
  else{
    title()
    if named{ident()}
    abs();oni-run-in-headings(body-flow(),levels:(3,));s("tables");s("figures");sect("Figure legends","figure-legends")
    declarations()
    refs()
    appendix()
    if mode=="complete"{
      if available("supplement"){pagebreak(weak:true);sect("Supplementary material","supplement")}
      if named and (available("cover-letter") or available("ai-declaration")){pagebreak(weak:true);sect("Cover letter","cover-letter");sect("AI-assisted editing","ai-declaration")}
    }else{
      if available("supplement"){notice([Supplementary material is supplied separately.])}
      if named and (available("cover-letter") or available("ai-declaration")){notice([Cover letter and any AI-assisted editing disclosure are supplied separately.])}
    }
  }
}
