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
  let separate=m("table_layout",d:"separate")=="separate"
  let combine(a,b)=if has(a) and has(b) and a!=b{a+parbreak()+b}else if has(a){a}else{b}
  let aff(a)=a.affiliation_list.map(u=>u.name).filter(has).dedup()
  set document(title:meta.title,author:authors.map(a=>a.name))
  show:oni-academic-defaults
  show:oni-figures
  set page(paper:"a4",margin:25.4mm,numbering:"1",number-align:bottom+right)
  set text(font:("Times New Roman",)+latin-serif,size:12pt,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:7.6mm,all:false),leading:1.8pt,spacing:1.8pt,justify:true)
  let note-counter=counter("jp-endnote")
  set footnote.entry(separator:none,clearance:0pt,gap:0pt,indent:0pt)
  show footnote.entry:_=>[]
  show footnote:f=>context{
    note-counter.step()
    context{
      let i=note-counter.get().first()
      [#metadata((index:i,body:f.body))<jp-note>#link(label("jp-note-"+str(i)),super(str(i)))]
    }
  }
  set heading(numbering:none)
  show heading.where(level:1).or(heading.where(level:2)):set par(first-line-indent:0pt,justify:false)
  show heading.where(level:1):h=>context block(width:100%,sticky:true,above:27.6pt,below:13.8pt,align(center,text(size:12pt,weight:"regular",upper(h.body))))
  show heading.where(level:2):h=>block(width:100%,sticky:true,above:13.8pt,below:13.8pt,align(center,text(size:10pt,weight:"regular",upper(h.body))))
  show heading.where(level:3):it=>[#text(size:12pt,weight:"regular",style:"italic",it.body)#h(7.6mm)]
  show heading.where(level:4).or(heading.where(level:5)):it=>[#text(size:11pt,weight:"regular",style:"italic",it.body)#h(7.6mm)]
  let title()={
    if has(meta.title){block(width:100%,sticky:true,below:8pt,align(center,text(size:14pt,weight:"bold",meta.title)))}
    if has(m("title_other")){block(width:100%,sticky:true,below:13.8pt,align(center,emph([(#m("title_other"))])))}
  }
  let identities(details:false)=if named{
    for a in authors{
      block(width:100%,above:2pt,below:3pt,align(center,{
        set par(first-line-indent:0pt,justify:false,spacing:1.8pt)
        [#a.name#if a.at("corresponding",default:false){[\*]}]
        if aff(a).len()>0{parbreak();[(#aff(a).join("; "))]}
        if details and has(a.at("email",default:"")){parbreak();a.email}
        if details and has(a.at("orcid",default:"")){parbreak();[ORCID: #a.orcid]}
      }))
    }
    if details and has(m("author_contacts")){m("author_contacts");parbreak()}
  }
  let author-notes(keys:("author-notes","acknowledgements","funding"))=if named{
    for (k,t) in (("author-notes",l([Nota pengarang],[Author notes])),("acknowledgements",l([Penghargaan],[Acknowledgements])),("funding",l([Pembiayaan],[Funding]))){
      if k in keys and has(s(k)){block(above:8pt,[#strong(t): #s(k)])}
    }
  }
  if mode in ("complete","title-page") and (named or mode=="title-page"){
    title();identities(details:true);author-notes(keys:if mode=="title-page"{("author-notes","acknowledgements","funding")}else{("author-notes",)})
    if mode=="title-page" or not ("abstract","abstract-en","abstract-ms","body","appendix","bibliography","figures","tables").any(k=>has(s(k))){return}
    pagebreak(weak:true)
  }
  title()
  if mode=="main"{identities()}
  let keys=meta.keywords_list.join("; ")
  let english=if ms{s("abstract-en")}else{combine(s("abstract"),s("abstract-en"))}
  let malay=if ms{combine(s("abstract"),s("abstract-ms"))}else{s("abstract-ms")}
  let abs(t,c,k,kt)=if has(c) or has(k){
    block(width:100%,above:13.8pt,below:13.8pt,{
      set text(size:12pt,style:"italic")
      set par(first-line-indent:0pt,justify:true,spacing:1.8pt)
      align(center,t);v(13.8pt)
      if has(c){c;parbreak()}
      if has(k){block(above:13.8pt,[#kt: #k])}
    })
  }
  abs([ABSTRACT],english,if ms{m("keywords_other")}else{keys},[Keywords])
  abs([ABSTRAK],malay,if ms{keys}else{m("keywords_other")},[Kata kunci])
  if has(m("jel")){block(width:100%,below:13.8pt,[JEL: #m("jel")])}
  set figure(numbering:"1",gap:6pt)
  show figure.where(kind:image):set figure(supplement:l([Rajah],[Figure]))
  show figure.where(kind:table):set figure(supplement:l([Jadual],[Table]))
  show figure.caption:c=>context block(width:100%,sticky:c.kind==table,above:6pt,below:6pt,align(center,[#upper(c.supplement) #if c.numbering!=none{[#c.counter.display(c.numbering). ]}#c.body]))
  set table(align:left+top,inset:4pt)
  show table.cell:set text(size:11pt)
  show table.cell:set par(first-line-indent:0pt,leading:1.65pt,spacing:1.65pt,justify:false)
  set math.equation(numbering:"(1)",number-align:right)
  let fnum(f)=counter(figure.where(kind:table)).at(f.location()).first()
  let dest(n)=label("jp-table-"+str(n))
  let record(f)=context{
    let p=oni-parts(f)
    if p==none{return f}
    let n=fnum(f)
    pdf.artifact([#metadata((origin:f.location(),n:n,numbering:f.numbering,supplement:f.supplement,body:p.body,title:p.title,translated:p.translated,note:p.note,footnotes:p.footnotes))<jp-deferred-table>])
  }
  let collect(c)={
    show figure.where(kind:table):f=>record(f)
    show table:t=>pdf.artifact([#metadata((n:none,body:t))<jp-deferred-table>])
    c
  }
  show ref:r=>context{
    let f=r.element
    if separate and f!=none and f.func()==figure and f.kind==table and query(<jp-deferred-table>).any(m=>m.value.at("origin",default:none)==f.location()){
      let sup=if r.supplement==auto{f.supplement}else{r.supplement}
      link(dest(fnum(f)),[#if sup!=none{[#sup ]}#numbering(f.numbering,fnum(f))])
    }else{r}
  }
  let content=oni-run-in-headings(s("body"),levels:(3,4,5))
  for c in (content,s("figures"),s("tables")).filter(has){if separate{collect(c)}else{c}}
  if separate{context for x in query(<jp-deferred-table>).map(q=>q.value){
    pagebreak(weak:true)
    if x.n==none{x.body;continue}
    pdf.artifact([#metadata(none)#dest(x.n)])
    block(width:100%,sticky:true,below:6pt,align(center,[#upper(x.supplement) #numbering(x.numbering,x.n). #if x.title!=none{x.title}]))
    x.body
    if x.translated!=none{x.translated;parbreak()}
    if x.note!=none{x.note;parbreak()}
    x.footnotes
  }}
  context{
    let entries=query(<jp-note>).map(e=>e.value)
    if entries.len()>0 or has(s("notes")){
      pagebreak(weak:true)
      heading(numbering:none,l([NOTA AKHIR],[ENDNOTES]))
      for e in entries{block(width:100%,[#metadata(none)#label("jp-note-"+str(e.index))#super(str(e.index)) #e.body])}
      if has(s("notes")){s("notes")}
    }
  }
  if named{author-notes(keys:if mode=="main"{("author-notes","acknowledgements","funding")}else{("acknowledgements","funding")})}
  if has(s("bibliography")){
    pagebreak(weak:true)
    heading(numbering:none,l([RUJUKAN],[REFERENCES]))
    render-bib(s("bibliography"),size:12pt,leading:1.8pt,entry-spacing:1.8pt,hanging-indent:18pt)
  }
  if has(s("appendix")){
    counter(heading).update(0)
    set heading(numbering:(..ns)=>if ns.pos().len()==1{[#l([LAMPIRAN],[APPENDIX]) #numbering("A",ns.pos().first())]}else{numbering("A.1",..ns.pos())},supplement:l([Lampiran],[Appendix]))
    show heading.where(level:1):h=>context{
      pagebreak(weak:true)
      block(width:100%,sticky:true,above:14pt,below:13.8pt,align(center,[#counter(heading).display(h.numbering). #h.body]))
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
