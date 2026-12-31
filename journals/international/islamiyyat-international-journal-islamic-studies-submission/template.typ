#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  let slots = if meta.is_blind {slots + ("ai-declaration": slots.at("ai-declaration-blind", default: none))} else {slots}
  let m(k,d:"")=meta.at(k,default:d)
  let s(k)=slots.at(k,default:none)
  let has(x)=x not in (none,"",[],(),[ ])
  let named=not meta.is_blind
  let authors=if named{meta.authors}else{()}
  let ms=meta.lang_code=="ms"
  let ar=meta.lang_code=="ar"
  let l(e,m,a:[]) = if ar{a}else if ms{m}else{e}
  let combine(a,b)=if has(a) and has(b) and a!=b{a+parbreak()+b}else if has(a){a}else{b}
  let mode=m("export_mode",d:"main")
  let complete=mode=="complete"
  let affs(a)=a.affiliation_list.map(u=>u.name).filter(has).dedup()
  set document(title:meta.title,author:authors.map(a=>a.name))
  show:oni-academic-defaults.with(quote-inset:(x:12.7mm))
  show:oni-figures.with(layout:p=>{
    oni-figure-layout(p)
    v(7pt)
  })
  set page(paper:"a4",margin:25.4mm)
  set text(font:latin-serif,size:12pt,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:12.7mm,all:false),leading:1.8pt,spacing:1.8pt,justify:true)
  set heading(numbering:none)
  show heading:set par(first-line-indent:0pt,justify:false)
  show heading:set block(width:100%,sticky:true,above:13.8pt,below:13.8pt)
  show heading:set text(size:12pt,weight:"bold")
  set page(header:context{
    set text(size:9pt)
    set par(first-line-indent:0pt,justify:false)
    [Islāmiyyāt#h(1fr)#counter(page).display("1")]
  })
  set text(dir:if ar{rtl}else{ltr},top-edge:if ar{"bounds"}else{1em},bottom-edge:if ar{"bounds"}else{0pt})
  show heading.where(level:1):h=>block(width:100%,sticky:true,above:13.8pt,below:13.8pt,align(center,strong(upper(h.body))))
  show heading.where(level:2):h=>block(width:100%,sticky:true,above:13.8pt,below:13.8pt,align(center,emph(h.body)))
  show heading.where(level:3).or(heading.where(level:4)).or(heading.where(level:5)):set text(weight:"regular",style:"italic")
  set footnote.entry(separator:none,clearance:0pt,gap:0pt) if not complete
  show footnote.entry:f=>if complete{f}else{none}
  show footnote:f=>if complete{f}else{
    text(style:"italic",l(
      [ (Footnotes are not accepted. See Complete manuscript to review this note before incorporating it into the text.) ],
      [ (Nota kaki tidak diterima. Lihat Dokumen lengkap untuk menyemak nota ini sebelum memasukkannya ke dalam teks.) ],
      a:[ (لا تُقبل الحواشي. راجع المخطوط الكامل للاطلاع على هذه الحاشية قبل إدراجها في النص.) ],
    ))
  }
  let title(t,size:16pt,lang:meta.lang_code)=if has(t){block(width:100%,sticky:true,below:13.8pt,align(center,text(size:size,lang:lang,dir:if lang=="ar"{rtl}else{ltr},t)))}
  let people(details:false)=if named and authors.len()>0{
    for a in authors{
      block(width:100%,above:10pt,below:10pt,align(center,{
        set par(first-line-indent:0pt,justify:false)
        upper(a.name)
        if a.at("corresponding",default:false){super("*")}
        if affs(a).len()>0{parbreak();affs(a).join("; ")}
        if has(a.at("orcid",default:"")){parbreak();text(dir:ltr,[ORCID iD: #a.orcid])}
        if has(a.at("email",default:"")) and (details or a.at("corresponding",default:false)){parbreak();text(dir:ltr,[#a.email])}
      }))
    }
  }
  let keys=meta.keywords_list.join("; ")
  let abs(c,k,lang,lab,kw)=if has(c) or has(k){
    set text(lang:lang,dir:if lang=="ar"{rtl}else{ltr},font:latin-serif,size:12pt,top-edge:if lang=="ar"{"bounds"}else{1em},bottom-edge:if lang=="ar"{"bounds"}else{0pt})
    set par(first-line-indent:0pt,justify:true)
    if has(c){block(width:100%,sticky:true,above:13.8pt,below:13.8pt,align(center,strong(lab)));emph(c);parbreak()}
    if has(k){block(width:100%,above:13.8pt,[#strong(kw) #k])}
  }
  title(meta.title)
  title(m("title_other"),size:14pt,lang:if ar or ms{"en"}else{"ms"})
  people(details:mode!="main")
  if mode=="title-page"{return}
  let english=if not ms and not ar{combine(s("abstract"),s("abstract-en"))}else{s("abstract-en")}
  let malay=if ms{combine(s("abstract"),s("abstract-ms"))}else{s("abstract-ms")}
  let arabic=if ar{combine(s("abstract"),s("abstract-ar"))}else{s("abstract-ar")}
  if ar{abs(arabic,keys,"ar",[الملخص],[الكلمات المفتاحية:]);abs(english,m("keywords_other"),"en",[ABSTRACT],[Keywords:]);abs(malay,m("keywords_ms"),"ms",[ABSTRAK],[Kata kunci:])}
  else if ms{abs(malay,keys,"ms",[ABSTRAK],[Kata kunci:]);abs(english,m("keywords_other"),"en",[ABSTRACT],[Keywords:]);abs(arabic,m("keywords_ar"),"ar",[الملخص],[الكلمات المفتاحية:])}
  else{abs(english,keys,"en",[ABSTRACT],[Keywords:]);abs(malay,m("keywords_other"),"ms",[ABSTRAK],[Kata kunci:]);abs(arabic,m("keywords_ar"),"ar",[الملخص],[الكلمات المفتاحية:])}
  if not ("body","figures","tables","bibliography","appendix","acknowledgements","funding","author-contributions","ai-declaration","competing-interests","competing-interests-blind","ethics","ethics-blind").any(k=>has(s(k))){return}
  set page(columns:2)
  set columns(gutter:36pt)
  set figure(numbering:"1",gap:6pt)
  show figure.where(kind:image):set figure(supplement:l([Figure],[Rajah],a:[شكل]))
  show figure.where(kind:table):set figure(supplement:l([Table],[Jadual],a:[جدول]))
  show figure.caption:c=>context block(width:100%,sticky:c.kind==table,above:6pt,below:6pt,align(center,text(size:10pt,[
    #upper(c.supplement) #if c.numbering!=none{[#c.counter.display(c.numbering): ]}#c.body
  ])))
  set table(align:start+top,inset:4pt)
  show table.cell:set text(size:10pt)
  show table.cell:set par(first-line-indent:0pt,leading:1.5pt,spacing:1.5pt,justify:false)
  set math.equation(numbering:"(1)")
  set footnote(numbering:"1")
  show footnote.entry:set par(first-line-indent:0pt,leading:1.8pt,spacing:1.8pt)
  for k in ("body","figures","tables"){if has(s(k)){s(k);parbreak()}}
  if named{
    let a=(s("acknowledgements"),s("funding")).filter(has)
    if a.len()>0{heading(numbering:none,l([Acknowledgement],[Penghargaan],a:[الشكر والتقدير]));a.join(parbreak())}
  }
  if named and has(s("author-contributions")){heading(numbering:none,l([AUTHORS' CONTRIBUTIONS],[SUMBANGAN PENGARANG],a:[مساهمات المؤلفين]));s("author-contributions")}
  if has(s("ai-declaration")){heading(numbering:none,l([Declaration of Generative AI and AI-assisted technologies in the writing process],[Pengisytiharan AI Generatif dan teknologi bantuan AI dalam proses penulisan],a:[إقرار استخدام الذكاء الاصطناعي التوليدي في الكتابة]));s("ai-declaration")}
  let co=if named{s("competing-interests")}else{s("competing-interests-blind")}
  heading(numbering:none,l([CONFLICT OF INTEREST],[KONFLIK KEPENTINGAN],a:[تضارب المصالح]))
  if has(co){co}
  let et=if named{s("ethics")}else{s("ethics-blind")}
  heading(numbering:none,l([ETHICS STATEMENT],[PERNYATAAN ETIKA],a:[بيان الأخلاقيات]))
  if has(et){et}
  if has(s("bibliography")){
    heading(numbering:none,l([References],[Rujukan],a:[المراجع]))
    {set text(dir:ltr,lang:"en");render-bib(s("bibliography"),size:10pt,leading:3.2pt,entry-spacing:3.2pt,hanging-indent:10mm)}
  }
  if has(s("appendix")){
    set page(columns:1)
    counter(heading).update(0)
    set heading(numbering:(..ns)=>if ns.pos().len()==1{[#l([Appendix],[Lampiran],a:[الملحق]) #numbering("A",ns.pos().first())]}else{numbering("A.1",..ns.pos())},supplement:l([Appendix],[Lampiran],a:[الملحق]))
    show heading.where(level:1):h=>context{
      pagebreak(weak:true)
      block(width:100%,sticky:true,above:13.8pt,below:13.8pt,strong([#counter(heading).display(h.numbering). #h.body]))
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
      if x.func()==heading and x.depth==1{
        part(run)
        run=()
        counter(figure.where(kind:image)).update(0)
        counter(figure.where(kind:table)).update(0)
        counter(math.equation).update(0)
        x
      }else{run.push(x)}
    }
    part(run)
  }
}
