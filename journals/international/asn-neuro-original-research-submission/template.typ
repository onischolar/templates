#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults
  show:oni-figures
  let s(k)=slots.at(k,default:none)
  let m(k,d:"")=meta.at(k,default:d)
  let named=not meta.is_blind
  let authors=if named{meta.authors}else{()}
  let has(x)=x not in (none,[],[ ],"",())
  let safe(k)=s(if named{k}else{k+"-blind"})
  let mode=m("document_part",d:"main")
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:1in,numbering:"1",number-align:top+right)
  set text(font:latin-serif,size:12pt,lang:"en",region:"US",top-edge:1em,bottom-edge:0pt)
  set par(leading:15.6pt,spacing:15.6pt,first-line-indent:0pt,justify:false)
  set heading(numbering:none)
  show heading:set text(size:12pt,weight:"bold")
  show heading:set block(above:20pt,below:15.6pt,sticky:true)
  show heading.where(level:1):set align(center)
  show heading.where(level:3):set text(style:"italic")
  show heading.where(level:4):set text(style:"italic",weight:"regular")
  set figure.caption(separator:[. ])
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.caption:set par(leading:15.6pt,spacing:15.6pt)
  show table.cell:set par(leading:15.6pt,spacing:0pt)
  set table(stroke:(x:none,y:.6pt),inset:4pt)
  let units(a)=a.at("affiliation_list",default:()).map(u=>u.name).filter(has).dedup()
  let orgs=authors.map(units).flatten().dedup()
  let title()=if has(meta.title){block(width:100%,above:0pt,below:15.6pt,align(center,strong(meta.title)))}
  let front()={
    title()
    if named and authors.len()>0{
      align(center,authors.map(a=>[#a.name#if units(a).len()>0{super(units(a).map(u=>numbering("a",orgs.position(x=>x==u)+1)).join(","))}]).join([, ]))
      for (i,u) in orgs.enumerate(){block(width:100%,[ #super(numbering("a",i+1)) #u ])}
      let contacts=authors.filter(a=>a.at("corresponding",default:false))
      if contacts.len()==0{
        let c=authors.find(a=>has(a.at("email",default:"")))
        if c!=none{contacts=(c,)}
      }
      for a in contacts{block([Corresponding author: #a.name; #a.at("email",default:"")])}
      if has(m("correspondence")){block(m("correspondence"))}
      for a in authors{
        if has(a.at("orcid",default:"")){block([ORCID (#a.name): #a.orcid])}
        if has(a.at("present_address",default:"")){block([Present address (#a.name): #a.present_address])}
        if has(a.at("note",default:"")){block([#a.name: #a.note])}
      }
    }
  }
  let sec(label,v,level:1)=if has(v){heading(numbering:none,level:level,label);v;parbreak()}
  let methods-note()={
    sec([Ethics statement],safe("ethics"),level:2)
    sec([Informed consent],safe("consent"),level:2)
    sec([Use of artificial intelligence in research],safe("ai-methods"),level:2)
  }
  let body()={
    let b=s("body")
    let pieces=if has(b){b.at("children",default:(b,))}else{()}
    let i=pieces.position(h=>h.func()==heading and h.depth==1 and lower(number-text(h.body)) in ("methods","materials and methods","methodology","material and methods"))
    if i==none{pieces.join();methods-note()}else{
      let n=pieces.slice(i+1).position(h=>h.func()==heading and h.depth==1)
      let cut=if n==none{pieces.len()}else{i+1+n}
      pieces.slice(0,cut).join()
      methods-note()
      pieces.slice(cut).join()
    }
    s("tables");s("figures")
  }
  let refs()={
    if has(s("bibliography")) or has(s("bib_manual")){
      heading(numbering:none)[References]
      if has(s("bibliography")){render-bib(s("bibliography"),size:12pt,leading:15.6pt,entry-spacing:15.6pt,hanging-indent:36pt)}
      else{s("bib_manual")}
    }
  }
  let appendix()=if has(s("appendix")){
    let b=s("appendix");set heading(numbering:"A.1",supplement:[Appendix])
    counter(heading).update(0)
    b
  }
  let supplement()=if has(s("supplementary")) or has(s("supplementary-caption")){
    title()
    heading(numbering:none)[Supplementary material]
    counter(figure.where(kind:image)).update(0);counter(figure.where(kind:table)).update(0)
    set figure(numbering:"S1")
    set math.equation(numbering:"(S1)")
    s("supplementary");s("supplementary-caption")
  }
  if mode=="title-page"{front();return}
  if mode=="cover"{if named{front();sec([Cover letter],s("cover-letter"))};return}
  if mode=="graphical-abstract"{set page(numbering:none);set figure(numbering:none);show figure:f=>f.body;s("graphical-abstract");return}
  if mode=="supplement"{supplement();return}
  front()
  sec([Abstract],s("abstract"))
  if meta.keywords_list.len()>0{block([*Keywords:* #meta.keywords_list.join("; ")])}
  body()
  if named{sec([Acknowledgments],s("acknowledgements"));sec([Author contributions],s("author-contributions"))}
  sec([Declaration of generative AI and AI-assisted technologies in writing],safe("ai-writing"))
  sec([Disclosure statement],safe("conflicts"))
  sec([Funding],safe("funding"))
  sec([Data availability statement],safe("data-availability"))
  refs()
  appendix()
  if mode=="complete"{
    if has(s("supplementary")) or has(s("supplementary-caption")){pagebreak(weak:true);supplement()}
    if has(s("graphical-abstract")){pagebreak(weak:true);sec([Graphical abstract],s("graphical-abstract"))}
    if named and has(s("cover-letter")){pagebreak(weak:true);sec([Cover letter],s("cover-letter"))}
  }else{
    sec([Supplementary material],s("supplementary-caption"))
    if has(s("supplementary")){[Supplementary material is supplied separately.];parbreak()}
    if has(s("graphical-abstract")){[The graphical abstract is supplied separately.];parbreak()}
    if named and has(s("cover-letter")){[The cover letter is supplied separately.];parbreak()}
  }
}
