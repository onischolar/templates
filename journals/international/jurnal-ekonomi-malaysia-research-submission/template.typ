#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show: oni-academic-defaults
  show: oni-figures
  let g(k,d:"")=meta.at(k,default:d)
  let s(k)=slots.at(k,default:none)
  let has(v)=v not in (none,"",[],[ ],())
  let named=not meta.is_blind
  let authors=if named{meta.authors}else{()}
  let pv(k)=if named{g(k)}else{""}
  let ms=meta.lang_code=="ms"
  let l(m,e)=if ms{m}else{e}
  let mode=g("export_mode",d:"manuscript")
  let combine(a,b)=if has(a) and has(b) and a!=b{a+parbreak()+b}else if has(a){a}else{b}
  let units(a)=a.at("affiliation_list",default:()).map(u=>u.name).filter(has).dedup()
  let title()={
    block(width:100%,sticky:true,below:13.8pt,align(center,text(size:14pt,top-edge:14pt,weight:"bold",meta.title)))
    if has(g("title_other")){block(width:100%,below:13.8pt,align(center,text(size:14pt,top-edge:14pt,weight:"bold",g("title_other"))))}
  }
  let identities()=for a in authors{
    align(center,{strong(upper(a.name));if units(a).len()>0{parbreak();units(a).join("; ")}})
    v(6pt)
  }
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:25.4mm,numbering:"1",footer:context align(right,str(counter(page).get().first())))
  set text(font:("Times New Roman",)+latin-serif,size:12pt,top-edge:12pt,bottom-edge:0pt,hyphenate:false)
  set par(first-line-indent:(amount:12.7mm,all:false),leading:1.8pt,spacing:1.8pt,justify:true)
  set heading(numbering:none)
  show heading:it=>{
    let size=if it.level==1{12pt}else if it.level==2{11pt}else{10pt}
    block(width:100%,sticky:true,above:27.6pt,below:13.8pt,align(center,text(size:size,top-edge:size,weight:"bold",upper(it.body))))
  }
  let sect(t,c)=if has(c){heading(numbering:none,t);c;parbreak()}
  let contacts()=if named{
    set par(first-line-indent:0pt,justify:false,spacing:6pt)
    for a in authors{
      [#a.name #if a.at("corresponding",default:false){[\*]}]
      if units(a).len()>0{parbreak();units(a).join("; ")}
      if has(a.at("email",default:"")){parbreak();[#l([E-mel:],[E-mail:]) #a.email]}
      parbreak()
    }
    for (k,label) in (("permanent_address",l([Alamat tetap:],[Permanent address:])),("corresponding_address",l([Alamat surat-menyurat:],[Correspondence address:])),("corresponding_email",l([E-mel:],[Corresponding email:])),("corresponding_phone",l([Telefon:],[Telephone:]))){
      if has(pv(k)){[#label #pv(k)];parbreak()}
    }
  }
  let note-counter=counter("jem-note")
  let collect-note(it)=context {
    note-counter.step()
    context {
      let i=note-counter.get().first()
      [#metadata((index:i,body:it.body,origin:it.location()))<jem-note>#link(label("jem-note-"+str(i)),super(str(i)))]
    }
  }
  set footnote.entry(separator:none,clearance:0pt,gap:0pt,indent:0pt)
  show footnote.entry: _=>[]
  show footnote:collect-note
  title()
  if mode=="title-page"{
    identities();contacts()
    if named{
      sect(l([PENGHARGAAN],[ACKNOWLEDGEMENT]),combine(s("acknowledgements"),s("funding")))
      sect(l([KONFLIK KEPENTINGAN],[CONFLICT OF INTEREST]),combine(s("conflicts-of-interest"),g("conflict_statement")))
    }
    return
  }
  identities()
  let main=s("abstract")
  let en=if not ms{combine(main,s("abstract-en"))}else{s("abstract-en")}
  let malay=if ms{combine(main,s("abstract-ms"))}else{s("abstract-ms")}
  let keys=meta.keywords_list.join("; ")
  let abs(c,t,k,kt)=if has(c) or has(k){
    block(width:100%,above:13.8pt,below:13.8pt,{
      set par(first-line-indent:0pt,leading:1.8pt,spacing:1.8pt,justify:true)
      align(center,text(style:"italic",weight:"bold",t));v(13.8pt)
      if has(c){emph(c)}
      if has(k){parbreak();v(13.8pt);emph([#kt: #k])}
    })
  }
  abs(en,[ABSTRACT],if ms{g("keywords_other")}else{keys},[Keywords])
  if has(g("jel")){block(width:100%,below:13.8pt,[JEL: #g("jel")])}
  abs(malay,[ABSTRAK],if ms{keys}else{g("keywords_other")},[Kata kunci])
  set figure(numbering:"1",gap:4pt)
  show figure.where(kind:image):set figure(supplement:l([Rajah],[Figure]))
  show figure.where(kind:table):set figure(supplement:l([Jadual],[Table]))
  show figure:set block(above:13.8pt,below:13.8pt)
  show figure.caption:set text(size:9pt,top-edge:9pt)
  show figure.caption:set par(first-line-indent:0pt,leading:1.35pt,spacing:1.35pt)
  show figure.caption:it=>context block(width:100%,sticky:it.kind==table,align(center,[#upper(it.supplement) #it.counter.display(it.numbering). #it.body]))
  set table(align:left+top,inset:4pt)
  show table.cell:set text(size:9pt,top-edge:9pt)
  show table.cell:set par(first-line-indent:0pt,leading:1.35pt,spacing:1.35pt)
  set math.equation(numbering:"(1)")
  let endnotes()=context {
    let entries=query(<jem-note>).map(e=>e.value)
    if entries.len()>0 or has(s("notes")){
      heading(numbering:none,l([NOTA],[ENDNOTES]))
      for e in entries{block(width:100%,[#metadata(none)#label("jem-note-"+str(e.index))#super(str(e.index)) #e.body])}
      if has(s("notes")){s("notes")}
    }
  }
  s("body");s("figures");s("tables")
  if named{
    sect(l([PENGHARGAAN],[ACKNOWLEDGEMENT]),combine(s("acknowledgements"),s("funding")))
    sect(l([KONFLIK KEPENTINGAN],[CONFLICT OF INTEREST]),combine(s("conflicts-of-interest"),g("conflict_statement")))
  }else{sect(l([KONFLIK KEPENTINGAN],[CONFLICT OF INTEREST]),g("blind_conflict_statement"))}
  endnotes()
  if has(s("bibliography")) or has(s("bib_manual")){
    heading(numbering:none,l([RUJUKAN],[REFERENCES]))
    if has(s("bibliography")){render-bib(s("bibliography"),size:12pt,leading:1.8pt,entry-spacing:1.8pt,hanging-indent:12.7mm)}else{s("bib_manual")}
  }
  if named{contacts()}
  if has(s("appendix")){
    counter(heading).update(0)
    set heading(numbering:"A.1",supplement:l([Lampiran],[Appendix]))
    show heading.where(level:1):it=>{
      pagebreak(weak:true)
      counter(figure.where(kind:table)).update(0)
      counter(figure.where(kind:image)).update(0)
      counter(math.equation).update(0)
      context block(width:100%,sticky:true,below:13.8pt,align(center,strong([#l([LAMPIRAN],[APPENDIX]) #counter(heading).display("A"): #it.body])))
    }
    set figure(numbering:n=>numbering("A-1",calc.max(counter(heading).get().first(),1),n))
    set math.equation(numbering:n=>[(#numbering("A-1",calc.max(counter(heading).get().first(),1),n))])
    s("appendix")
  }
}
