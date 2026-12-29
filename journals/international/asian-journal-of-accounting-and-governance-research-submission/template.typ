#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  let m(k,d:"")=meta.at(k,default:d)
  let s(k)=slots.at(k,default:none)
  let has(x)=x not in (none,"",[],(),[ ])
  let named=not meta.is_blind
  let authors=if named{meta.authors}else{()}
  let ms=meta.lang_code=="ms"
  let l(a,b)=if ms{a}else{b}
  let mode=m("export_mode",d:"main")
  let combine(a,b)=if has(a) and has(b) and a!=b{a+parbreak()+b}else if has(a){a}else{b}
  let aff(a)=a.affiliation_list.map(u=>u.name).filter(has).dedup()
  set document(title:meta.title,author:authors.map(a=>a.name))
  show:oni-academic-defaults
  show:oni-figures
  set page(paper:"us-letter",margin:25.4mm,numbering:"1",number-align:bottom+right)
  set text(font:latin-serif,size:12pt,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:12.7mm,all:false),leading:8.7pt,spacing:8.7pt,justify:true)
  set heading(numbering:none)
  show heading:set par(first-line-indent:0pt,justify:false)
  show heading:set text(size:12pt,weight:"bold")
  show heading:set block(width:100%,sticky:true,above:25pt,below:12pt)
  show heading.where(level:1):h=>block(width:100%,sticky:true,above:25pt,below:12pt,align(center,strong(upper(h.body))))
  show heading.where(level:2):set text(size:12pt)
  show heading.where(level:3):set text(size:11pt,style:"italic")
  show heading.where(level:4).or(heading.where(level:5)):set text(size:10pt,style:"italic")
  let title()={
    if has(meta.title){block(width:100%,sticky:true,below:12pt,align(center,text(size:14pt,weight:"bold",meta.title)))}
    if has(m("title_other")){block(width:100%,sticky:true,below:12pt,align(center,emph([(#m("title_other"))])))}
  }
  let identities(details:false)=if named{
    for a in authors{
      block(width:100%,above:4pt,below:6pt,align(center,{
        set par(first-line-indent:0pt,justify:false)
        strong(a.name)
        if aff(a).len()>0{parbreak();aff(a).join("; ")}
        if details and has(a.at("email",default:"")){parbreak();a.email}
        if details and has(a.at("orcid",default:"")){parbreak();[ORCID: #a.orcid]}
      }))
    }
  }
  if mode in ("complete","title-page") and (named or mode=="title-page"){
    title();identities(details:true)
    if mode=="title-page" or not ("abstract","abstract-en","abstract-ms","body","bibliography","appendix","figures","tables").any(k=>has(s(k))){return}
    pagebreak(weak:true)
  }
  title()
  if mode=="main"{identities()}
  let keys=meta.keywords_list.join("; ")
  let abs(t,c,k,kt)=if has(c) or has(k){
    heading(numbering:none,t)
    set par(first-line-indent:0pt,justify:true)
    if has(c){emph(c);parbreak()}
    if has(k){block(width:100%,above:10pt,emph([#kt: #k]))}
  }
  let english=if ms{s("abstract-en")}else{combine(s("abstract"),s("abstract-en"))}
  let malay=if ms{combine(s("abstract"),s("abstract-ms"))}else{s("abstract-ms")}
  if ms{abs([ABSTRAK],malay,keys,[Kata kunci]);abs([ABSTRACT],english,m("keywords_other"),[Keywords])}
  else{abs([ABSTRACT],english,keys,[Keywords]);abs([ABSTRAK],malay,m("keywords_other"),[Kata kunci])}
  set figure(numbering:"1",gap:6pt)
  show figure.where(kind:image):set figure(supplement:l([Rajah],[Figure]))
  show figure.where(kind:table):set figure(supplement:l([Jadual],[Table]))
  show figure.caption:c=>context block(width:100%,sticky:c.kind==table,above:6pt,below:6pt,align(center,text(size:12pt,[#upper(c.supplement) #if c.numbering!=none{[#c.counter.display(c.numbering). ]}#c.body])))
  set table(align:left+top,inset:4pt)
  show table.cell:set text(size:12pt)
  show table.cell:set par(first-line-indent:0pt,leading:8.7pt,spacing:8.7pt,justify:false)
  set math.equation(numbering:"(1)")
  set footnote(numbering:"1")
  show footnote.entry:set par(first-line-indent:0pt,leading:8.7pt,spacing:8.7pt)
  for k in ("body","figures","tables"){if has(s(k)){s(k);parbreak()}}
  if named{
    let a=(s("acknowledgements"),s("funding")).filter(has)
    if a.len()>0{heading(numbering:none,l([PENGHARGAAN],[ACKNOWLEDGEMENTS]));a.join(parbreak())}
  }
  if has(s("bibliography")){
    heading(numbering:none,l([RUJUKAN],[REFERENCES]))
    render-bib(s("bibliography"),size:12pt,leading:8.7pt,entry-spacing:8.7pt,hanging-indent:12.7mm)
  }
  if has(s("appendix")){
    counter(heading).update(0)
    set heading(numbering:(..ns)=>if ns.pos().len()==1{[#l([LAMPIRAN],[APPENDIX]) #numbering("A",ns.pos().first())]}else{numbering("A.1",..ns.pos())},supplement:l([Lampiran],[Appendix]))
    show heading.where(level:1):h=>context{
      pagebreak(weak:true)
      block(width:100%,sticky:true,above:14pt,below:12pt,align(center,strong([#counter(heading).display(h.numbering). #h.body])))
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
 }
