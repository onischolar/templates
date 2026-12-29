#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  let m(k,d:"")=meta.at(k,default:d)
  let s(k)=slots.at(k,default:none)
  let has(x)=x not in (none,"",[],(),[ ])
  let named=not meta.is_blind
  let authors=if named{meta.authors}else{()}
  let mode=m("export_mode",d:"main")
  let l(a,b)=b
  let aff(a)=a.affiliation_list.map(u=>u.name).filter(has).dedup()
  let units=authors.map(aff).flatten().dedup()
  let lead=15.6pt
  set document(title:meta.title,author:authors.map(a=>a.name))
  show:oni-academic-defaults
  show:oni-figures
  set page(paper:"a4",margin:25.4mm,numbering:"1",number-align:bottom+right)
  set text(font:latin-sans,size:12pt,top-edge:1em,bottom-edge:0pt,lang:"en",region:"GB")
  set par(first-line-indent:(amount:6.35mm,all:false),leading:lead,spacing:lead,justify:false)
  set heading(numbering:"1.1")
  show heading:set par(first-line-indent:0pt,justify:false)
  show heading:set block(width:100%,sticky:true,above:27.6pt,below:15.6pt)
  show heading:set text(size:12pt,weight:"bold")
  show heading.where(level:3).or(heading.where(level:4)):set text(style:"italic",size:11pt)
  let title()=if has(meta.title){block(width:100%,sticky:true,below:15.6pt,align(center,text(size:14pt,weight:"bold",meta.title)))}
  let identities(details:false)=if named and authors.len()>0{
    block(width:100%,below:15.6pt,align(center,authors.map(a=>{
      let tags=aff(a).map(u=>numbering("a",units.position(v=>v==u)+1)).join(",")
      [#a.name#if has(tags){super(tags)}#if a.at("corresponding",default:false){super([\*])}]
    }).join([, ])))
    for (i,u) in units.enumerate(){block(width:100%,below:6pt,[#super(numbering("a",i+1)) #u])}
    if details{
      for a in authors.filter(a=>a.at("corresponding",default:false)){
        block(width:100%,below:6pt,[Corresponding author: #a.name#if has(a.at("email",default:"")){[, #a.email]}])
      }
      if has(m("contact_details")){m("contact_details");parbreak()}
      for a in authors.filter(a=>has(a.at("orcid",default:""))){[#a.name: #a.orcid];parbreak()}
    }
  }
  let abstract()={
    if has(s("abstract")){block(width:100%,above:8pt,below:15.6pt,[#strong[Abstract:] #s("abstract")])}
    if meta.keywords_list.len()>0{block(width:100%,above:6pt,[#strong[Keywords:] #meta.keywords_list.join(", ")])}
    if has(m("jel")){block(width:100%,above:6pt,below:15.6pt,[#strong[JEL classification:] #m("jel")])}
  }
  let section(t,c)=if has(c){heading(numbering:none,t);c;parbreak()}
  let refs()=if has(s("bibliography")){heading(numbering:none)[References];render-bib(s("bibliography"),size:12pt,leading:lead,entry-spacing:lead,hanging-indent:12.7mm)}
  let statements()=if named{
    section([Acknowledgements],s("acknowledgements"))
    section([Funding],s("funding"))
  }
  if mode=="title-page"{
    title();identities(details:true);abstract();statements();return
  }
  if mode=="cover-letter"{
    title()
    if named{section([Cover letter],s("cover-letter"))}
    return
  }
  if mode=="derivation"{
    title();section([Separate derivation for review],s("derivation"));refs();return
  }
  title()
  identities(details:mode=="complete")
  abstract()
  set figure(numbering:"1",gap:6pt)
  show figure.caption:set block(width:100%,below:6pt,above:6pt,sticky:true)
  show figure.caption:set align(left)
  set table(align:left+top,inset:4pt)
  show table.cell:set text(size:12pt)
  show table.cell:set par(first-line-indent:0pt,leading:lead,spacing:lead,justify:false)
  set math.equation(numbering:"(1)",number-align:right)
  show math.equation:set block(above:13.8pt,below:13.8pt)
  set footnote(numbering:"1")
  show footnote.entry:set text(size:12pt)
  show footnote.entry:set par(leading:lead,spacing:lead,first-line-indent:0pt)
  for k in ("body","figures","tables"){if has(s(k)){s(k);parbreak()}}
  statements()
  if mode=="main" and has(s("derivation")){block(width:100%,above:10pt,below:10pt)[Full formula derivations are supplied separately for review. Select Export file → Separate derivation.]}
  if named and mode=="main" and has(s("cover-letter")){block(width:100%,above:10pt,below:10pt)[The cover letter is a separate submission file. Select Export file → Cover letter.]}
  refs()
  if has(s("appendix")){
    counter(heading).update(0)
    set heading(numbering:(..ns)=>if ns.pos().len()==1{[#l([LAMPIRAN],[APPENDIX]) #numbering("A",ns.pos().first())]}else{numbering("A.1",..ns.pos())},supplement:l([Lampiran],[Appendix]))
    show heading.where(level:1):h=>context{
      pagebreak(weak:true)
      block(width:100%,sticky:true,above:14pt,below:15.6pt,align(center,[#counter(heading).display(h.numbering). #h.body]))
    }
    let part(run)=if run.len()>0{context{
      let a=numbering("A",calc.max(1,counter(heading).get().first()))
      set figure(numbering:n=>a+str(n))
      set math.equation(numbering:n=>[(#a#n)])
      run.join()
    }}
    let parts=s("appendix").at("children",default:(s("appendix"),))
    let run=()
    if not parts.any(x=>x.func()==heading and x.depth==1){heading[ ]}
    for x in parts{
      if x.func()==heading and x.depth==1{part(run);run=();counter(figure.where(kind:image)).update(0);counter(figure.where(kind:table)).update(0);counter(math.equation).update(0);x}
      else{run.push(x)}
    }
    part(run)
  }
  if mode=="complete"{
    if has(s("derivation")){pagebreak(weak:true);section([Separate derivation for review],s("derivation"))}
    if named and has(s("cover-letter")){pagebreak(weak:true);section([Cover letter],s("cover-letter"))}
  }
}
