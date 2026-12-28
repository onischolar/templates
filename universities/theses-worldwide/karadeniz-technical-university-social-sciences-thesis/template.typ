#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  let tr=meta.lang_code=="tr"
  let l(t,e)=if tr{t}else{e}
  let g(k,d:"")=meta.at(k,default:d)
  let s(k)=slots.at(k,default:none)
  let has(v)=v not in (none,"",[],[ ],())
  let named=not meta.is_blind
  let priv(k)=if named{g(k)}else{""}
  let a=if named and meta.authors.len()>0{meta.authors.first().name}else{""}
  let author=if has(a) and has(priv("author_surname")) and a.split(" ").len()>1{a.split(" ").slice(0,-1).join(" ")+" "+priv("author_surname")}else{a}
  let phd=g("degree",d:"master")=="doctor"
  let deg=l(if phd{"Doktora Tezi"}else{"Yüksek Lisans Tezi"},if phd{"Doctoral Thesis"}else{"Master’s Thesis"})
  let dep=g("department")
  let adv=priv("advisor")
  let date=g("date")
  let font=("Times New Roman",)+latin-serif
  let coverfont=("Hurme Geometric Sans 1",)+latin-sans
  let color=if phd{rgb("#500202")}else{rgb("#01426a")}
  let accent=rgb("#d95a32")
  let up(v)=if tr{upper(v.replace("i","İ").replace("ı","I"))}else{upper(v)}
  let next()=pagebreak(weak:true)
  let ords=if tr{("BİRİNCİ","İKİNCİ","ÜÇÜNCÜ","DÖRDÜNCÜ","BEŞİNCİ","ALTINCI","YEDİNCİ","SEKİZİNCİ","DOKUZUNCU","ONUNCU")}else{("FIRST","SECOND","THIRD","FOURTH","FIFTH","SIXTH","SEVENTH","EIGHTH","NINTH","TENTH")}
  let lead=8pt
  let single=1.65pt
  let continued-page(page,last)=if page>0{context {
    let f=query(selector(figure.where(kind:table)).before(here())).at(-1,default:none)
    if f!=none{[#f.supplement #f.counter.at(f.location()).first() #l([(devamı)],[(continued)])]}
  }}
  show: oni-academic-defaults.with(continued:continued-page)
  show: oni-figures
  set document(title:meta.title,author:if has(a){(a,)}else{()})
  set text(font:font,size:11pt,top-edge:11pt,bottom-edge:0pt)
  set page(paper:"a4",margin:0pt,numbering:none,fill:color)
  set par(leading:single,spacing:single,first-line-indent:0pt,justify:false)
  {
    set text(font:coverfont,weight:"bold")
    place(top+left,dx:57mm,rect(width:153mm,height:250mm,stroke:none,fill:white))
    place(top+left,dx:50mm,rect(width:2mm,height:297mm,stroke:none,fill:white))
    place(top+left,dx:53mm,rect(width:1mm,height:297mm,stroke:none,fill:accent))
    place(top+left,dx:55mm,rect(width:.75mm,height:297mm,stroke:none,fill:white))
    place(top+left,dx:64mm,dy:12mm,image("assets/wordmark.png",width:114mm,alt:"Karadeniz Technical University, Institute of Social Sciences"))
    place(top+left,dx:100mm,dy:76mm,block(width:110mm,height:174mm,clip:true,image("assets/watermark.png",width:185mm,alt:"Decorative Karadeniz Technical University watermark")))
    place(top+left,dx:64mm,dy:73mm,line(length:103mm,stroke:(paint:accent,thickness:1mm)))
    place(top+left,dx:64mm,dy:79mm,block(width:139mm,{
      set text(size:16pt,top-edge:16pt,hyphenate:false)
      set par(leading:3pt,spacing:3pt)
      up(meta.title)
    }))
    if has(dep){place(top+left,dx:31mm,dy:40mm,rotate(-90deg,reflow:true,origin:center,block(width:210mm,align(center,text(size:18pt,top-edge:18pt,fill:white,up(dep))))))}
    if has(author){place(top+left,dx:67mm,dy:150mm,block(width:135mm,text(size:14pt,top-edge:14pt,up(author))))}
    if has(date){place(top+left,dx:67mm,dy:200mm,block(width:135mm,text(size:14pt,top-edge:14pt,[TRABZON - #up(date)])))}
    place(top+left,dx:63mm,dy:261mm,block(width:137mm,align(center,text(size:16pt,top-edge:16pt,fill:white,up(deg)))))
    v(1pt)
  }
  next()
  set page(fill:white,margin:(left:30mm,right:25mm,top:30mm,bottom:25mm))
  align(center,{
    set text(weight:"bold")
    l([KARADENİZ TEKNİK ÜNİVERSİTESİ \ SOSYAL BİLİMLER ENSTİTÜSÜ],[KARADENIZ TECHNICAL UNIVERSITY \ INSTITUTE OF SOCIAL SCIENCES])
    if has(dep){parbreak();up(dep)}
    if has(g("program")){parbreak();up(g("program"))}
    v(1fr)
    up(meta.title)
    v(1fr)
    up(deg)
    v(12mm)
    if has(author){author;parbreak()}
    if has(priv("orcid")){[ORCID: #priv("orcid")];parbreak()}
    v(1fr)
    if has(adv){[#l([Tez Danışmanı:],[Supervisor:]) #adv];parbreak()}
    if has(priv("coadvisor")){priv("coadvisor");parbreak()}
    v(1fr)
    if has(date){up(date);parbreak()}
    [TRABZON]
  })
  next()
  counter(page).update(2)
  set page(numbering:"I",footer:none)
  let front(t,centered:true)={
    v(17mm)
    show heading:set text(size:11pt,top-edge:11pt,weight:"bold")
    show heading:set block(width:100%,sticky:true,above:0pt,below:19pt)
    show heading:set par(leading:lead,spacing:lead,first-line-indent:0pt,justify:false)
    show heading.where(level:1):it=>if centered{align(center,it.body)}else{it.body}
    heading(level:1,numbering:none,t)
  }
  if named and (has(a) or has(s("approval"))){
    front(l([ONAY],[APPROVAL]))
    set par(leading:lead,spacing:14pt,justify:true,first-line-indent:10mm)
    l([#author tarafından hazırlanan “#meta.title” adlı çalışma, #priv("defense_date") tarihinde yapılan savunma sınavı sonucunda #if g("decision")=="majority"{[oy çokluğu]}else{[oy birliği]} ile #deg olarak kabul edilmiştir.],[The thesis entitled “#meta.title” prepared by #author was successfully defended on #priv("defense_date") and accepted as a #deg.])
    if has(s("approval")){parbreak();s("approval")}
    let members=(adv,priv("coadvisor")).filter(has)+priv("jury").split(";").map(str.trim).filter(has)
    if members.len()>0{
      table(columns:(1fr,33mm),stroke:(x:none,y:.5pt),align:left+bottom,inset:(x:3pt,y:7pt),
        table.header(strong(l([Jüri Üyeleri],[Committee Members])),strong(l([İmza],[Signature]))),
        ..members.map(j=>(block(width:100%,{j;v(10mm)}),line(length:100%,stroke:.5pt))).flatten())
    }
    l([Yukarıdaki imzaların, adı geçen öğretim üyelerine ait olduklarını onaylarım.],[I certify that the above signatures belong to the faculty members listed.])
    if has(priv("director")){v(12mm);align(right,[#priv("director") \ #l([Enstitü Müdürü],[Director])])}
    next()
  }
  if named and (has(a) or has(s("declaration"))){
    front(l([BİLDİRİM],[DECLARATION OF ORIGINALITY]))
    set par(first-line-indent:10mm,leading:lead,spacing:14pt,justify:true)
    if has(s("declaration")){s("declaration")}else{
      l([Karadeniz Teknik Üniversitesi Sosyal Bilimler Enstitüsü Tez Yazım Kılavuzuna uygun olarak hazırladığım bu tezde, akademik ve bilimsel etik kurallara uyduğumu, verileri tahrif etmediğimi, yazılı ve görsel kaynakları uygun biçimde belirttiğimi ve yararlandığım kaynakları eksiksiz gösterdiğimi beyan ederim. Üretken yapay zekâ araçları kullanıldıysa, ilgili etik rehberde belirtilen ilkelere uyulduğunu; beyanlarıma aykırı bir durumun akademik, idari ve hukuki sorumluluğunu kabul ettiğimi bildiririm.],[I hereby declare that this thesis was prepared in line with the Institute’s thesis writing guidelines and academic and scientific ethical standards, that its data have not been manipulated and its sources are fully acknowledged. Any use of generative AI is subject to the applicable ethical guidelines. I accept academic, administrative and legal responsibility for non-compliance.])
    }
    v(12mm)
    align(right,{line(length:40mm);parbreak();author;parbreak();priv("defense_date")})
    next()
  }
  counter(page).update(4)
  set page(numbering:"I",number-align:bottom+center,footer:context align(center,counter(page).display("I")))
  if named and (has(s("preface")) or has(s("acknowledgements")) or has(priv("funding"))){
    front(l([ÖNSÖZ],[PREFACE]))
    set par(first-line-indent:(amount:10mm,all:true),leading:lead,spacing:14pt,justify:true)
    s("preface")
    if has(s("acknowledgements")){parbreak();s("acknowledgements")}
    if has(priv("funding")){parbreak();priv("funding")}
    v(6mm)
    grid(columns:(1fr,1fr),align:(left,right),date,author)
    next()
  }
  if has(s("body")){
    front(l([İÇİNDEKİLER],[CONTENTS]))
    set par(leading:single,spacing:6pt,first-line-indent:0pt)
    show outline.entry.where(level:1):set text(weight:"bold")
    show outline.entry.where(level:1):e=>{
      if e.element.func()==heading and e.element.numbering!=none and e.element.supplement==l([Bölüm],[Chapter]){
        context {
          let n=counter(heading).at(e.element.location()).first()
          link(e.element.location(),block(width:100%,[#ords.at(n - 1,default:str(n)) #l([BÖLÜM],[CHAPTER]) #box(width:1fr,repeat[.]) #e.page()]))
          link(e.element.location(),block(width:100%,[#n. #if e.element.body.func()==text{up(e.element.body.text)}else{upper(e.element.body)} #box(width:1fr,repeat[.]) #e.page()]))
        }
      }else if e.element.func()==heading and e.element.numbering!=none and e.element.supplement==l([Ek],[Appendix]){
        context link(e.element.location(),block(width:100%,[#l([EK],[APPENDIX]) #counter(heading).at(e.element.location()).first(). #e.element.body #box(width:1fr,repeat[.]) #e.page()]))
      }else{e}
    }
    outline(title:none,depth:4,indent:10mm)
    next()
  }
  let explicit=s(if tr{"abstract-tr"}else{"abstract-en"})
  let main=if has(s("abstract")) and has(explicit) and explicit!=s("abstract"){s("abstract")+parbreak()+explicit}else if has(s("abstract")){s("abstract")}else{explicit}
  let other=s(if tr{"abstract-en"}else{"abstract-tr"})
  let abs(c,local)=if has(c){
    let ist=if local{tr}else{not tr}
    front(if ist{[ÖZET]}else{[ABSTRACT]})
    set text(lang:if ist{"tr"}else{"en"})
    set par(first-line-indent:0pt,leading:single,spacing:7.65pt,justify:true)
    c
    let k=if local{g("keywords_list",d:()).join(", ")}else{g("keywords_other")}
    if has(k){parbreak();[#strong(if ist{[Anahtar Kelimeler:]}else{[Keywords:]}) #k]}
    next()
  }
  abs(main,true);abs(other,false)
  let listing(t,target)=context if query(target).len()>0{front(t);align(right,l([Sayfa No],[Page No.]));outline(title:none,target:target);next()}
  listing(l([TABLOLAR LİSTESİ],[LIST OF TABLES]),figure.where(kind:table))
  listing(l([ŞEKİLLER LİSTESİ],[LIST OF FIGURES]),figure.where(kind:image))
  if has(s("abbreviations")){front(l([KISALTMALAR LİSTESİ],[LIST OF ABBREVIATIONS]));s("abbreviations");next()}
  counter(page).update(1)
  set page(numbering:"1",number-align:bottom+center,footer:context align(center,counter(page).display("1")))
  set par(first-line-indent:(amount:10mm,all:true),leading:lead,spacing:14pt,justify:true)
  set heading(numbering:"1.1.",supplement:l([Bölüm],[Chapter]))
  show heading:set text(weight:"bold",size:11pt,top-edge:11pt)
  show heading:set block(width:100%,sticky:true,above:19pt,below:14pt)
  show heading:set par(first-line-indent:10mm,leading:lead,spacing:6pt,justify:true)
  show heading.where(level:1):it=>{
    next();v(17mm)
    if it.numbering!=none{
      context {
        let n=counter(heading).get().first()
        align(center,strong([#ords.at(n - 1,default:str(n)) #l([BÖLÜM],[CHAPTER])]))
        v(10pt)
        [#counter(heading).display(it.numbering) #if it.body.func()==text{up(it.body.text)}else{upper(it.body)}]
      }
    }else{align(center,upper(it.body))}
  }
  show list:set list(indent:10mm,body-indent:3mm,spacing:0pt)
  show enum:set enum(indent:10mm,body-indent:5mm,spacing:0pt,numbering:"1)")
  set figure(numbering:"1",gap:6pt)
  show figure.where(kind:table):set figure(supplement:l([Tablo],[Table]))
  show figure.where(kind:image):set figure(supplement:l([Şekil],[Figure]))
  show figure.where(kind:image):set figure.caption(position:top)
  show figure:set block(above:19pt,below:19pt)
  show figure.caption:set text(size:11pt,top-edge:11pt)
  show figure.caption:set par(first-line-indent:0pt,leading:single,spacing:single)
  show figure.caption:it=>context block(width:100%,sticky:it.kind==table,align(center,[#it.supplement #it.counter.display(it.numbering). #it.body]))
  set table(align:left+top,inset:(x:3pt,y:4pt))
  show table.cell:set text(size:11pt,top-edge:11pt)
  show table.cell:set par(first-line-indent:0pt,leading:single,spacing:single,justify:false)
  show footnote.entry:set text(size:9pt,top-edge:9pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:1.35pt,spacing:1.35pt)
  set math.equation(numbering:"(1)")
  show quote.where(block:true):it=>block(inset:(left:10mm,right:10mm),above:19pt,below:19pt,{
    set text(size:10pt,top-edge:10pt)
    set par(first-line-indent:0pt,leading:1.5pt,spacing:1.5pt,justify:true)
    it.body
    if it.attribution!=none{it.attribution}
  })
  if has(s("introduction")){heading(level:1,numbering:none,l([GİRİŞ],[INTRODUCTION]));s("introduction")}
  s("body")
  s("figures");s("tables")
  if has(s("conclusion")){heading(level:1,numbering:none,l([SONUÇ VE ÖNERİLER],[CONCLUSION AND RECOMMENDATIONS]));s("conclusion")}
  if has(s("bibliography")) or has(s("bib_manual")){
    next();front(l([KAYNAKÇA],[REFERENCES]))
    if has(s("bibliography")){render-bib(s("bibliography"),size:11pt,leading:single,entry-spacing:7.65pt,hanging-indent:10mm)}else{s("bib_manual")}
  }
  if has(s("appendix")) or has(s("ethics-decision")){
    next()
    {
      show heading.where(level:1):it=>align(center,text(size:28pt,top-edge:28pt,weight:"bold",it.body))
      align(horizon+center,heading(level:1,numbering:none,l([EKLER],[APPENDICES])))
    }
    next()
    counter(heading).update(0)
    set heading(numbering:"1.1.",supplement:l([Ek],[Appendix]))
    show heading.where(level:1):it=>{next();context [#l([EK],[APPENDIX]) #counter(heading).display("1"). #it.body]}
    s("appendix")
    if has(s("ethics-decision")){heading(level:1,l([Etik Kurul Onayı],[Ethics Committee Approval]));s("ethics-decision")}
  }
  if named and (has(s("vita")) or has(priv("email"))){
    next();front(l([ÖZGEÇMİŞ],[CURRICULUM VITAE]));s("vita")
    if has(priv("email")){parbreak();priv("email")}
  }
  next()
  set page(margin:0pt,numbering:none,footer:none,fill:color)
  place(top+left,dx:42mm,rect(width:1mm,height:297mm,stroke:none,fill:accent))
  place(top+left,dx:45mm,dy:116mm,image(if phd{"assets/back-logo-phd.jpg"}else{"assets/back-logo-master.jpg"},width:122mm,alt:"Karadeniz Technical University emblem"))
  place(top+left,dx:49mm,dy:250mm,rect(width:20mm,height:1mm,fill:accent,stroke:none))
  place(top+left,dx:49mm,dy:253mm,rect(width:20mm,height:20mm,fill:white,stroke:none))
  if has(priv("qr_pdf")){place(top+left,dx:49mm,dy:253mm,image("/"+priv("qr_pdf"),width:20mm,height:20mm,fit:"contain",alt:"Thesis access QR code"))}
  v(1pt)
}
