#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let g(k,d:"")=str(meta.at(k,default:d))
  let s(k)=slots.at(k,default:none)
  let has(k)=s(k) not in (none,[])
  let named=not meta.is_blind
  let names=if named and meta.authors.len()>0{meta.authors.map(a=>a.name).join(", ")}else{""}
  let phd=g("degree_type",d:"master")=="doctor"
  let deg=if phd{"doktora"}else{"yüksek lisans"}
  let degree=if phd{"DOKTORA TEZİ"}else{"YÜKSEK LİSANS TEZİ"}
  let degree-en=if phd{"DOCTORAL DISSERTATION"}else{"MASTER'S THESIS"}
  let up(x)=upper(x.replace("i","İ").replace("ı","I"))
  let upc(c)=if c.has("text"){up(c.text)}else if c.has("children"){c.children.map(upc).join()}else{upper(c)}
  let titlecase(c)=if c.has("text"){
    c.text.split(" ").enumerate().map(((i,w))=>if w==""{w}else if i>0 and lower(w) in ("ve","ile","ya","da","de","için","gibi"){lower(w)}else{up(w.clusters().first())+w.clusters().slice(1).join()}).join(" ")
  }else if c.has("children"){c.children.map(titlecase).join()}else{c}
  let next()=pagebreak(weak:true)
  let verso()={next();v(1pt,weak:false);pagebreak()}
  let odd()=pagebreak(to:"odd",weak:true)
  let led=8.7pt
  set document(title:meta.title,author:if named{meta.authors.map(a=>a.name)}else{()})
  set text(font:latin-serif,size:12pt,lang:"tr",fill:black,top-edge:1em,bottom-edge:0pt)
  set page(paper:"a4",margin:(inside:4cm,outside:2.5cm,y:2.5cm),numbering:none)
  set par(first-line-indent:0pt,justify:true,leading:led,spacing:led+6pt)
  let cl(c,size:12pt,weight:"regular")=block(width:100%,above:0pt,below:0pt,{set par(first-line-indent:0pt,justify:false);align(center,text(size:size,weight:weight,c))})
  let cover(en:false,outer:false)={
    set par(first-line-indent:0pt,leading:2.1pt,spacing:2.1pt,justify:false)
    let title=if en{upper(g("title_en",d:meta.title))}else{up(meta.title)}
    let subtitle=g(if en{"subtitle_en"}else{"subtitle"})
    place(top+center,dy:.5cm,cl(if en{[ISTANBUL TECHNICAL UNIVERSITY]}else{[İSTANBUL TEKNİK ÜNİVERSİTESİ]},size:14pt,weight:"bold"))
    if named and has("cover-logo"){
      place(top+center,dy:3cm,{
        show figure:set figure(outlined:false)
        show figure:f=>f.body
        show image:set image(height:4cm,width:3cm,fit:"contain")
        s("cover-logo")
      })
    }
    place(top+center,dy:7.85cm,block(width:100%,height:2.65cm,above:0pt,below:0pt,align(center+bottom,context{
      let design(sz)={cl(title,size:sz,weight:"bold");if subtitle!=""{cl(subtitle,size:sz)}}
      let sz=if measure(design(14pt),width:if outer{16cm}else{14.5cm}).height>48.3pt{12pt}else{14pt}
      design(sz)
    })))
    place(top+center,dy:11.5cm,stack(dir:ttb,spacing:2.1pt,
      cl(if outer{names}else if named{[#if en{[Author:]}else{[Yazar:]} #names]},size:14pt),
      ..if not outer and named and g("advisor")!=""{(cl(if en{[Advisor: #g("advisor_en",d:g("advisor"))]}else{[Danışman: #g("advisor")]},size:14pt),)}else{()},
      ..if not outer and named and g("coadvisor")!=""{(cl(if en{[Co-Advisor: #g("coadvisor_en",d:g("coadvisor"))]}else{[Eş Danışman: #g("coadvisor")]},size:14pt),)}else{()}))
    place(top+center,dy:16.5cm,stack(dir:ttb,spacing:1.8pt,cl(if en{degree-en}else{degree}),
      ..if outer{()}else if en{(cl([Submitted in partial fulfillment of the requirements]),cl(if phd{[for the degree of Doctor of Philosophy]}else{[for the degree of #if g("master_degree",d:"ms")=="ma"{[Master of Arts]}else{[Master of Science]}]}))}else{(cl([#if phd{[Doktora]}else{[Yüksek lisans]} derecesi gerekliliklerinin kısmen]),cl([yerine getirilmesi amacıyla sunulmuştur]))}))
    place(top+center,dy:21.5cm,stack(dir:ttb,spacing:1.8pt,
      cl(if en{[Graduate School]}else{[Lisansüstü Eğitim Enstitüsü]}),
      cl(g(if en{"department_en"}else{"department"})),cl(g(if en{"program_en"}else{"program"})),
      if not outer and named{cl([#if en{[Student Number:]}else{[Öğrenci Numarası:]} #g("student_id")])}else{v(12pt)},
      cl(g(if en{"date_en"}else{"date_month"}))))
    v(1pt,weak:false)
  }
  {
    set page(margin:2.5cm)
    cover(outer:true)
    verso()
  }
  cover()
  verso()
  cover(en:true)
  verso()
  counter(figure.where(kind:image)).update(0)
  let sig(label,who,inst:"")=grid(columns:(44mm,1fr,35mm),column-gutter:3pt,align:left+top,
    label,stack(dir:ttb,spacing:1.8pt,who,if inst!=""{inst}),line(length:35mm,stroke:.4pt))
  if named{
    {
      set par(first-line-indent:0pt,leading:1.8pt,spacing:1.8pt)
      v(2.5cm)
      if has("approval"){s("approval")}else{
        [İstanbul Teknik Üniversitesi Lisansüstü Eğitim Enstitüsünün #g("student_id") numaralı #deg öğrencisi #names, ilgili yönetmeliklerde belirtilen tüm şartları yerine getirdikten sonra hazırladığı #emph(meta.title) başlıklı tezini, aşağıda imzaları bulunan jüri önünde başarıyla savunmuş; tez, kapsam ve nitelik bakımından #deg derecesi için yeterli bulunmuştur.]
        place(top+left,dy:6.5cm,sig([Danışman:],g("advisor"),inst:"İstanbul Teknik Üniversitesi"))
        let co=g("coadvisor")!=""
        if co{place(top+left,dy:8.5cm,sig([Eş Danışman:],g("coadvisor"),inst:g("coadvisor_institution")))}
        let members=g("committee").split("\n").filter(x=>x!="")
        for i in range(if phd{5}else{3}){
          let raw=members.at(i,default:"")
          let m=if raw.contains(" | "){raw.split(" | ")}else{raw.split("|")}
          place(top+left,dy:(if co{10.5cm}else{8.5cm})+i*2cm,sig(if i==0{[Jüri Üyeleri:]}else{[]},m.first(default:""),inst:m.at(1,default:"")))
        }
        place(top+left,dy:22.5cm,grid(columns:(44mm,1fr),align:left+top,[Savunma Tarihi:],g("defense_date")))
      }
    }
    verso()
    {
      set par(first-line-indent:0pt,leading:1.8pt,spacing:1.8pt)
      v(2.5cm)
      if has("declaration"){s("declaration")}else{
        [Bu tezde yer alan tüm veri ve bilgilerin akademik dürüstlük ve etik davranış ilkeleri doğrultusunda elde edildiğini ve sunulduğunu beyan ederim. Ayrıca, söz konusu ilkeler gereğince, başka kişi, kurum veya Üretken Yapay Zekâ araçlarının katkılarının açıkça belirtildiği durumlar haricinde, tezin entelektüel içeriğinin tamamının tarafıma ait özgün bir çalışma niteliği taşıdığını da beyan ederim.]
        v(1.5cm)
        sig([Yazar:],names)
        place(top+left,dy:14.5cm,block(width:100%,{
          [Bu #deg tezinin araştırma ve yazım sürecinin izlenmesi ve yönlendirilmesi konusundaki danışmanlık sorumluluklarımı akademik dürüstlük ve etik davranış ilkeleri doğrultusunda yerine getirdiğimi beyan ederim.]
          v(1.5cm)
          sig([Danışman:],g("advisor"))
          if g("coadvisor")!=""{v(16pt);sig([Eş Danışman:],g("coadvisor"))}
        }))
      }
    }
    verso()
  }
  if named and has("dedication"){
    place(right+horizon,text(weight:"bold",style:"italic",s("dedication")))
    v(1pt,weak:false)
    verso()
  }
  let initial=if named{if has("dedication"){11}else{9}}else{5}
  let footer(kind)=context {
    let start=query(metadata.where(value:if kind=="i"{"itu-front"}else{"itu-body"})).first().location().page()
    let n=here().page() - start + if kind=="i"{initial}else{1}
    align(center,text(size:12pt,if kind=="i"{numbering("i",n)}else{str(n)}))
  }
  set page(numbering:"i",footer:footer("i"),header:none,footer-descent:7.36mm)
  counter(page).update(initial)
  metadata("itu-front")
  set heading(numbering:none)
  show heading:set text(size:12pt,weight:"bold")
  show heading:set par(first-line-indent:0pt)
  let front(t,centered:false)={
    odd()
    v(72pt,weak:false)
    show heading:set block(above:0pt,below:led+18pt,sticky:true)
    align(if centered{center}else{left},heading(level:1,numbering:none,outlined:true,t))
  }
  if named and (has("preface") or has("acknowledgements")){
    front([ÖNSÖZ])
    set par(leading:1.8pt,spacing:6pt)
    if has("preface"){s("preface")}
    if has("acknowledgements"){s("acknowledgements")}
    v(12pt)
    align(right,names)
    next()
  }
  context if query(heading.where(outlined:true)).len()>0{
    front([İÇİNDEKİLER])
    set par(leading:1.8pt,spacing:1.8pt,first-line-indent:0pt)
    align(right,underline(strong[Sayfa]))
    v(12pt)
    show outline.entry:e=>link(e.element.location(),block(width:100%,inset:(left:if e.level>1{(e.level - 1)*.4cm}else{0pt}),{
      let top=e.level==1 and e.element.numbering!="Ek A:"
      set text(weight:if top{"bold"}else{"regular"})
      [#e.prefix()#if top and e.element.numbering!=none{[.]} #if e.element.numbering=="Ek A:"{titlecase(e.body())}else if top{upc(e.body())}else if e.level==2{titlecase(e.body())}else{e.body()} #box(width:1fr,repeat[.]) #e.page()]
    }))
    outline(title:none,depth:4,indent:auto)
    next()
  }
  for (k,t) in (("abbreviations",[KISALTMALAR]),("symbols",[SEMBOLLER])){
    if has(k){front(t);{set par(leading:1.8pt,spacing:1.8pt);s(k)};next()}
  }
  let lists(t,kind)=context if query(figure.where(kind:kind,outlined:true)).len()>0{
    front(t)
    set par(leading:1.8pt,spacing:1.8pt)
    align(right,underline(strong[Sayfa]))
    v(12pt)
    outline(title:none,target:figure.where(kind:kind,outlined:true))
    next()
  }
  lists([ÇİZELGE LİSTESİ],table)
  lists([ŞEKİL LİSTESİ],image)
  let abstract(en:false)={
    odd()
    v(72pt,weak:false)
    {
      set par(leading:1.8pt,spacing:1.8pt)
      cl([#if en{upper(g("title_en",d:meta.title))}else{up(meta.title)}#if g(if en{"subtitle_en"}else{"subtitle"})!=""{[: #g(if en{"subtitle_en"}else{"subtitle"})]}],weight:"bold")
    }
    v(18pt)
    {show heading:set block(above:0pt,below:led+18pt,sticky:true);align(center,heading(level:1,numbering:none,if en{[ABSTRACT]}else{[ÖZET]}))}
    {set par(leading:1.8pt,spacing:6pt);s(if en{"abstract-en"}else{"abstract"})}
    next()
  }
  if has("abstract"){abstract()}
  if has("abstract-en"){abstract(en:true)}
  odd()
  set page(numbering:"1",footer:footer("1"))
  counter(page).update(1)
  metadata("itu-body")
  counter(heading).update(0)
  let ch=state("itu-chapter","")
  let num(n)={let c=ch.get();if c==""{str(n)}else{[#c.#n]}}
  let reset(c)={
    ch.update(c)
    counter(figure.where(kind:image)).update(0)
    counter(figure.where(kind:table)).update(0)
    counter(math.equation).update(0)
  }
  set figure(numbering:num,gap:6pt)
  show figure.where(kind:table):set figure(supplement:[Çizelge])
  show figure.where(kind:image):set figure(supplement:[Şekil])
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:image):set figure.caption(position:top)
  show figure.caption:set par(first-line-indent:0pt,leading:1.8pt,spacing:1.8pt,justify:false)
  show figure.caption:it=>block(width:100%,sticky:true,align(center,context {
    let n=it.counter.display(it.numbering)
    [#strong[#it.supplement #n:] #emph(it.body)#if not repr(it.body).contains(".]"){[.]}]
  }))
  show figure:set block(above:12pt,below:12pt)
  set table(align:left+top)
  show table.cell:set text(size:11pt)
  show table.cell:set par(first-line-indent:0pt,leading:2pt,spacing:2pt)
  show table.cell:it=>align(left+top,it)
  show figure.where(kind:table):f=>context {
    let t=f.body.fields().at("children",default:(f.body,)).first()
    let hd=t.fields().at("children",default:()).first(default:none)
    if f.caption==none or hd==none or hd.func()!=table.header or not oni-exceeds-page(t,share:1){f}else{
      let n=t.columns.len()
      let equal=t.columns.all(x=>x==auto)
      let available=145mm
      let w=if equal{available}else{measure(t,width:available).width}
      // The continued caption is part of the repeated native header; the top rule is immediately below it.
      set table(stroke:(_,y)=>if y==0{(bottom:.5pt)})
      show table.cell:c=>context {
        let head=c.y==0
        let continued=head and here().page()>f.location().page()
        let cap=if continued{
          let n=[#ch.at(f.location()).#f.caption.counter.at(f.location()).first()]
          block(width:w,above:0pt,below:0pt,align(center,{
            set text(size:12pt)
            set par(first-line-indent:0pt,leading:1.8pt,spacing:1.8pt,justify:false)
            [#strong[Çizelge #n (devamı):] #emph(f.caption.body).]
          }))
        }else{[]}
        let gap=if continued{measure(cap,width:w).height+6pt}else{0pt}
        block(width:if equal{w*c.colspan/n}else{auto},above:0pt,below:0pt,{
          if head and c.x==0{
            if continued{place(top+left,pdf.artifact(cap))}
            place(top+left,dy:gap,line(length:w,stroke:.9pt))
          }
          if continued{v(gap,weak:false)}
          c
        })
      }
      f
    }
  }
  set math.equation(numbering:n=>[(#num(n))],supplement:[Denklem])
  show math.equation:set block(above:6pt,below:6pt)
  show footnote.entry:set text(size:10pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:1.8pt,spacing:1.8pt,justify:true)
  set footnote.entry(clearance:12pt)
  set list(marker:[●],indent:.63cm,body-indent:.63cm)
  set enum(indent:.63cm,body-indent:.63cm)
  show quote.where(block:true):it=>block(inset:(left:1.25cm),it.body)
  {
    set heading(numbering:"1.1")
    show heading.where(level:1):h=>{
      odd()
      v(72pt,weak:false)
      let n=counter(heading).at(h.location()).first()
      reset(str(n))
      block(width:100%,above:0pt,below:led+18pt,sticky:true,[#strong[#n. #upc(h.body)]])
    }
    show heading.where(level:2):h=>block(above:led+18pt,below:led+12pt,sticky:true,strong([#numbering(h.numbering,..counter(heading).at(h.location())) #titlecase(h.body)]))
    show heading.where(level:3):h=>block(above:led+12pt,below:led+6pt,sticky:true,h)
    show heading.where(level:4):h=>block(above:led+12pt,below:led+6pt,sticky:true,h)
    show heading.where(level:5):h=>block(above:led+6pt,below:led,sticky:true,strong(h.body))
    show heading.where(level:6):h=>block(above:led+6pt,below:led,sticky:true,strong(h.body))
    s("body")
  }
  if has("bibliography"){
    front([KAYNAKLAR])
    render-bib(s("bibliography"),size:12pt,leading:1.8pt,entry-spacing:6pt,hanging-indent:1.25cm)
  }
  if has("appendix"){
    front([EKLER])
    set par(leading:1.8pt,spacing:6pt)
    counter(heading).update(0)
    set heading(numbering:"Ek A:")
    let first=state("itu-first-app",true)
    show heading.where(level:1):h=>context{
      if first.get(){first.update(false)}else{odd();v(72pt,weak:false)}
      let n=counter(heading).at(h.location()).first()
      reset(numbering("A",n))
      block(above:led+18pt,below:led+12pt,sticky:true,strong([Ek #numbering("A",n): #titlecase(h.body)]))
    }
    show heading.where(level:2):set heading(outlined:false,numbering:none)
    show heading.where(level:2):h=>context block(above:led+12pt,below:led+6pt,sticky:true,strong([Ek #ch.get()#counter(heading).at(h.location()).at(1,default:1): #h.body]))
    show heading.where(level:3):set heading(outlined:false,numbering:none)
    show heading.where(level:4):set heading(outlined:false,numbering:none)
    let a=s("appendix")
    let ns=if a.has("children"){a.children}else{(a,)}
    if not ns.any(x=>x.func()==heading and x.fields().at("depth",default:x.fields().at("level",default:1))==1){heading(level:1)[Ek]}
    a
  }
  if named and has("biography"){
    front([ÖZGEÇMİŞ])
    set par(leading:1.8pt,spacing:6pt)
    block([*Adı Soyadı:* #names])
    parbreak()
    set heading(outlined:false,numbering:none)
    show heading:h=>block(above:18pt,below:6pt,strong(upc(h.body)))
    s("biography")
  }
}
