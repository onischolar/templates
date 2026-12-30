#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults
  let s(k)=slots.at(k,default:none)
  let g(k,d:"")=meta.at(k,default:d)
  let has(x)=x not in (none,"",[],[ ])
  let available(k)=has(s(k))
  let mode=g("document_part",d:"manuscript")
  let named=not meta.is_blind
  let authors=if named{meta.authors}else{()}
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:1in,numbering:"1",number-align:bottom+right)
  set text(font:("Times New Roman",)+latin-serif,size:12pt,lang:meta.lang_code,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:0pt,leading:15.6pt,spacing:15.6pt,justify:false)
  set heading(numbering:none)
  show heading:set text(size:12pt,weight:"bold")
  show heading:set par(first-line-indent:0pt)
  show heading:set block(width:100%,above:15.6pt,below:8pt,sticky:true)
  show heading.where(level:3):set text(style:"italic")
  show heading.where(level:4):set text(weight:"regular",style:"italic")
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.caption:set par(first-line-indent:0pt,leading:15.6pt,spacing:15.6pt)
  set table(align:left+top,inset:(x:4pt,y:4pt))
  show table.cell:set par(first-line-indent:0pt,leading:15.6pt,spacing:15.6pt)
  set math.equation(numbering:"(1)")
  show raw.where(block:true):oni-raw-block
  show footnote.entry:set text(size:10pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:13pt,spacing:13pt)
  show:oni-figures
  let title()=if has(meta.title){block(width:100%,below:15.6pt,sticky:true,align(center,strong(meta.title)))}
  let sect(t,k)=if available(k){heading(numbering:none,t);s(k);parbreak()}
  let ident()=if named{
    for a in authors{
      block(width:100%,sticky:true,strong(a.name))
      let units=a.affiliation_list.map(u=>u.at("name",default:"")).filter(has).dedup()
      if units.len()>0{block(units.join("; "))}
      for (lab,x) in (("Department",a.at("department",default:"")),("Location",a.at("location",default:"")),("Author note",a.at("note",default:"")),("Present address",a.at("present_address",default:"")),("Address",a.at("address",default:"")),("Telephone",a.at("phone",default:"")),("Email",a.at("email",default:"")),("ORCID",a.at("orcid",default:""))){if has(x){block([#lab: #x])}}
      if a.at("corresponding",default:false){block([Corresponding author])}
    }
    sect("Author note","author-note");sect("Contact details","contact-details");sect("Present address details","present-address")
    sect("Acknowledgements","acknowledgements");sect("Funding","funding");sect("Author contributions","author-contributions");sect("Permissions","permissions")
    if available("conflicts"){sect("Declaration of interest statement","conflicts")}else if g("conflict_status")=="none"{heading(numbering:none)[Declaration of interest statement];[The authors report no competing interests.]}
    sect("Ethical approval statement","ethics")
    heading(numbering:none)[Data availability statement]
    if available("data-availability"){s("data-availability")}
    sect("AI use disclosure","ai-declaration")
  }
  let abstract()={
    sect("Abstract","abstract")
    if meta.keywords_list.len()>0{block(width:100%,[*Keywords:* #meta.keywords_list.join("; ")])}
  }
  let prereg-key=if named{"preregistration"}else{"preregistration-blind"}
  let prereg()=if available(prereg-key){block([*Preregistration:* #s(prereg-key)])}
  let flow()={
    let sequence=(("introduction","Introduction"),("methods","Methods"),("results","Results"),("discussion","Discussion"),("conclusions","Conclusions"))
    let keys=sequence.map(p=>p.first())
    let b=s("body")
    let bits=if available("body"){b.at("children",default:(b,))}else{()}
    let groups=()
    let group=(head:none,items:())
    for item in bits{
      if item.func()==heading and item.depth==1{if group.head!=none or group.items.len()>0{groups.push(group)};group=(head:item,items:())}else{group.items.push(item)}
    }
    if group.head!=none or group.items.len()>0{groups.push(group)}
    let matches(h)=if h==none{()}else{
      let k=lower(number-text(h.body))
      if k in ("results and discussion","results & discussion"){("results","discussion")}
      else if k in ("discussion and conclusions","discussion and conclusion"){("discussion","conclusions")}
      else{let k=(background:"introduction",method:"methods","materials and methods":"methods","method and materials":"methods",methodology:"methods","research methods":"methods",conclusion:"conclusions").at(k,default:k);if k in keys{(k,)}else{()}}
    }
    let represented=groups.map(x=>matches(x.head)).flatten()
    let emitted=()
    for group in groups{
      let match=matches(group.head)
      if match.len()>0{
        let at=keys.position(k=>k==match.first())
        for (key,h) in sequence.slice(0,at){if key not in represented and key not in emitted{
          if available(key){sect(h,key)}
          if key=="methods" and available(prereg-key){if not available(key){sect("Preregistration",prereg-key)}else{prereg()}}
          emitted.push(key)
        }}
      }
      if group.head!=none{group.head}
      for key in match{if key not in emitted and available(key){s(key);parbreak()}}
      group.items.join()
      if "methods" in match and "methods" not in emitted{prereg()}
      emitted+=match
      parbreak()
    }
    for (key,h) in sequence{if key not in emitted{
      if available(key){sect(h,key)}
      if key=="methods" and available(prereg-key){if not available(key){sect("Preregistration",prereg-key)}else{prereg()}}
    }}
    s("tables");s("figures");sect("Figure legends","figure-legends")
  }
  let refs()=if available("bibliography") or available("bib_manual"){
    heading(numbering:none)[References]
    if available("bibliography"){render-bib(s("bibliography"),size:12pt,leading:15.6pt,entry-spacing:15.6pt,hanging-indent:0.5in)}else{s("bib_manual")}
  }
  let appendix()=if available("appendix"){
    let bits=s("appendix").at("children",default:(s("appendix"),))
    let cuts=range(bits.len()).filter(i=>bits.at(i).func()==heading and bits.at(i).at("depth",default:1)==1)
    for i in range(calc.max(1,cuts.len())){
      let letter=numbering("A",i+1)
      let start=if i==0{0}else{cuts.at(i)}
      let stop=cuts.at(i+1,default:bits.len())
      {
        for c in (heading,figure.where(kind:image),figure.where(kind:table),math.equation){counter(c).update(0)}
        set figure(numbering:n=>[#letter#n])
        set math.equation(numbering:n=>[(#letter#n)])
        set heading(supplement:[Appendix],numbering:(..n)=>if n.pos().len()==1{[Appendix #letter]}else{letter+"."+n.pos().slice(1).map(str).join(".")})
        if cuts.len()==0{heading([])}
        bits.slice(start,stop).join()
      }
    }
  }
  let checklist()={sect("Reporting checklist","reporting-checklist");sect("PRISMA checklist","prisma-checklist")}
  let supplemental()={
    if available("supplement"){heading(numbering:none)[Supplementary material];counter(figure.where(kind:image)).update(0);counter(figure.where(kind:table)).update(0);set figure(numbering:"S1");s("supplement")}
    sect("Supplementary captions","supplementary-caption")
    sect("Data files","data-files");sect("Analysis code or syntax","analysis-code")
  }
  let declarations()={
    if not named{
      let k=if named{"conflicts"}else{"conflicts-blind"}
      if available(k){sect("Declaration of interest statement",k)}else if g("conflict_status")=="none"{heading(numbering:none)[Declaration of interest statement];[The authors report no competing interests.]}
    }
    if not named{sect("Ethics statement","ethics-blind");sect("Data availability statement","data-availability-blind");sect("AI use declaration","ai-declaration-blind")}
  }
  if mode=="title"{title();ident()}
  else if mode=="cover"{title();if named{ident();sect("Cover letter","cover-letter")}}
  else if mode=="checklist"{title();checklist()}
  else if mode=="supplement"{title();supplemental();refs()}
  else{
    if named{title();ident();if available("abstract") or available("body"){pagebreak(weak:true)}}
    title();abstract();flow();declarations();refs();appendix()
    if mode=="complete"{supplemental();checklist();if named{sect("Cover letter","cover-letter")}}
    else{
      if ("supplement","supplementary-caption","data-files","analysis-code").any(available){block([Additional data or supplementary materials are supplied separately.])}
      if ("reporting-checklist","prisma-checklist").any(available){block([The reporting checklist is supplied separately.])}
      if named and available("cover-letter"){block([The cover letter accompanies the submission.])}
    }
  }
}
