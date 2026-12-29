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
  let mode=m("export_mode",d:"complete")
  let combine(a,b)=if has(a) and has(b) and a!=b{a+parbreak()+b}else if has(a){a}else{b}
  let aff(a)=a.affiliation_list.map(u=>u.name).filter(has).dedup()
  set document(title:meta.title,author:authors.map(a=>a.name))
  show:oni-academic-defaults.with(quote-inset:(left:42.55pt,right:47.3pt))
  show:oni-figures
  set page(paper:"a4",margin:25.4mm,numbering:"1",number-align:bottom+right)
  set text(font:("Times New Roman",)+latin-serif,size:12pt,top-edge:1em,bottom-edge:0pt,hyphenate:false)
  set par(first-line-indent:(amount:12.7mm,all:false),leading:1.8pt,spacing:7.8pt,justify:true)
  let note-counter=counter("jpm-endnote")
  show footnote:f=>context{
    note-counter.step()
    context {
      let i=note-counter.get().first()
      [#metadata((index:i,body:f.body))<jpm-note>#link(label("jpm-note-"+str(i)),super(str(i)))]
    }
  }
  set footnote.entry(separator:none,clearance:0pt,gap:0pt,indent:0pt)
  show footnote.entry:_=>[]
  set heading(numbering:none)
  show heading:set par(first-line-indent:0pt,justify:false)
  show heading:set block(width:100%,sticky:true,above:20pt,below:13.8pt)
  show heading:set text(size:12pt)
  show heading.where(level:1):h=>context block(width:100%,sticky:true,above:20pt,below:13.8pt,align(center,strong([#if h.numbering!=none{[#counter(heading).display(h.numbering) ]}#upper(h.body)])))
  show heading.where(level:2):set text(weight:"bold")
  show heading.where(level:3):set heading(numbering:(..ns)=>numbering("a.",ns.pos().last()))
  show heading.where(level:3):set text(weight:"regular")
  show heading.where(level:4):set heading(numbering:(..ns)=>numbering("i.",ns.pos().last()))
  show heading.where(level:4):set text(weight:"regular",style:"italic")
  show heading.where(level:5).or(heading.where(level:6)):set text(size:11pt,weight:"regular",style:"italic")
  show quote.where(block:true):set text(style:"italic")
  let title()={
    if has(meta.title){block(width:100%,sticky:true,below:13.8pt,align(center,text(size:18pt,weight:"bold",meta.title)))}
    if has(m("title_other")){block(width:100%,sticky:true,below:13.8pt,align(center,text(size:14pt,weight:"bold",[(#m("title_other"))])))}
  }
  let identities()=if named{
    for a in authors{
      set par(first-line-indent:0pt,justify:false,spacing:1.8pt)
      [#a.name#if a.at("corresponding",default:false){[\*]}];parbreak()
      if aff(a).len()>0{aff(a).join("; ");parbreak()}
      if has(a.at("email",default:"")){a.email;parbreak()}
      v(13.8pt)
    }
  }
  let content-present=("abstract","abstract-en","abstract-ms","body","figures","tables","bibliography","appendix","notes").any(k=>has(s(k)))
  if mode in ("complete","title-page") and (named or mode=="title-page"){
    title()
    if named{identities()}
    if mode=="title-page" or not content-present{return}
    pagebreak(weak:true)
  }
  title()
  if named and mode=="main" and authors.len()>0{
    block(width:100%,below:13.8pt,align(center,authors.map(a=>[#a.name#if a.at("corresponding",default:false){[\*]}]).join(", ")))
  }
  let abs(c,k,t,kt)=if has(c) or has(k){
    heading(numbering:none,t)
    set text(size:10pt)
    set par(first-line-indent:0pt,leading:1.5pt,spacing:6pt,justify:true)
    if has(c){c;parbreak()}
    if has(k){block(width:100%,above:8pt,[#strong(kt) #k])}
  }
  let english=if ms{s("abstract-en")}else{combine(s("abstract"),s("abstract-en"))}
  let malay=if ms{combine(s("abstract"),s("abstract-ms"))}else{s("abstract-ms")}
  let keys=meta.keywords_list.join("; ")
  if ms{abs(malay,keys,[ABSTRAK],[Kata Kunci:]);abs(english,m("keywords_other"),[ABSTRACT],[Key Words:])}
  else{abs(english,keys,[ABSTRACT],[Key Words:]);abs(malay,m("keywords_other"),[ABSTRAK],[Kata Kunci:])}
  set figure(numbering:"1",gap:6pt)
  show figure.where(kind:table):set figure(supplement:l([Jadual],[Table]))
  show figure.where(kind:image):set figure(supplement:l([Rajah],[Figure]))
  show figure.caption:c=>context block(width:100%,sticky:c.kind==table,above:6pt,below:6pt,align(center,text(size:10pt,[#upper(c.supplement) #if c.numbering!=none{[#c.counter.display(c.numbering). ]}#c.body])))
  set table(align:left+top,inset:4pt)
  show table.cell:set text(size:10pt)
  show table.cell:set par(first-line-indent:0pt,leading:1.5pt,spacing:1.5pt,justify:false)
  set math.equation(numbering:"(1)")
  if has(s("body")){s("body")}
  if has(s("figures")){s("figures")}
  if has(s("tables")){s("tables")}
  if named{
    let a=(s("acknowledgements"),s("funding")).filter(has)
    if a.len()>0{heading(numbering:none,l([PENGHARGAAN],[ACKNOWLEDGEMENTS]));a.join(parbreak())}
  }
  if has(s("bibliography")){heading(numbering:none,l([RUJUKAN],[REFERENCES]));render-bib(s("bibliography"),size:12pt,leading:1.8pt,entry-spacing:1.8pt,hanging-indent:12.7mm)}
  if has(s("appendix")){
    counter(heading).update(0)
    set heading(numbering:(..ns)=>if ns.pos().len()==1{[#l([LAMPIRAN],[APPENDIX]) #numbering("A",ns.pos().first())]}else{numbering("A.1",..ns.pos())},supplement:l([Lampiran],[Appendix]))
    show heading.where(level:1):h=>context{
      pagebreak(weak:true)
      block(width:100%,sticky:true,above:20pt,below:13.8pt,align(center,strong([#counter(heading).display(h.numbering). #h.body])))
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
  context {
    let entries=query(<jpm-note>).map(e=>e.value)
    if entries.len()>0 or has(s("notes")){
      pagebreak(weak:true)
      heading(numbering:none,l([NOTA AKHIR],[ENDNOTES]))
      for e in entries{block(width:100%,[#metadata(none)#label("jpm-note-"+str(e.index))#super(str(e.index)) #e.body])}
      if has(s("notes")){s("notes")}
    }
  }
}
