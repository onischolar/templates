#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let s(k)=slots.at(k,default:none)
  let has(k)=s(k) not in (none,[])
  let info(k)=if meta.at(k,default:none)==none{""}else{str(meta.at(k))}
  let named=not meta.is_blind
  let private(k)=if named{info(k)}else{""}
  let doctor=info("degree_type")=="doctor"
  let final=info("submission")!="initial"
  let degree=if doctor{[Doktora Tezi]}else{[Yüksek Lisans Tezi]}
  let degree-en=if doctor{[Ph.D. Thesis]}else{[Master's Thesis]}
  let student=if named{meta.authors.map(a=>a.name).join(", ")}else{""}
  let up(t)=upper(t.replace("i","İ").replace("ı","I"))
  let fresh()=pagebreak(weak:true)
  let main-lead=11pt * .725
  let front-lead=10pt * (1.15 * 1.25 - 1)
  let as-text(c)=if c.has("text"){c.text}else if c.has("children"){c.children.map(as-text).join()}else{""}
  set document(title:meta.title,author:if named{meta.authors.map(a=>a.name)}else{()})
  set text(font:latin-serif,lang:"tr",region:"TR",size:10pt,fill:black,top-edge:1em,bottom-edge:0pt)
  set par(justify:true,leading:front-lead,spacing:front-lead,first-line-indent:(amount:1cm,all:true))
  set page(paper:"a4",margin:(left:3.25cm,right:2.5cm,top:3cm,bottom:2.5cm),numbering:none)
  show link:set text(fill:black)
  let cl(c,size:11pt,bold:false)=block(width:100%,above:0pt,below:0pt,{
    set par(first-line-indent:0pt,justify:false,leading:2pt,spacing:2pt)
    align(center,text(size:size,weight:if bold{"bold"}else{"regular"},c))
  })
  let school()={
    cl([T.C.],bold:true,size:12pt)
    cl([FIRAT ÜNİVERSİTESİ],bold:true,size:12pt)
    cl([FEN BİLİMLERİ ENSTİTÜSÜ],bold:true,size:12pt)
  }
  // The separate institutional window binding is supplied by the institute; no logo is embedded.
  set page(margin:(left:3.25cm,right:2.5cm,top:2.5cm,bottom:2.5cm))
  school()
  place(top+left,dx:2.25cm,dy:15.5cm,block(width:11cm,height:7cm,{
    cl(meta.title,bold:true,size:12pt)
    v(10pt)
    cl(student,bold:true,size:11pt)
    v(4pt)
    cl(degree)
    cl([#up(info("department")) ANABİLİM DALI])
    if info("program")!=""{cl(info("program"),size:10pt)}
    cl([#up(info("month")) #info("year")],size:12pt)
  }))
  fresh()
  school()
  v(10pt)
  cl([#info("department") Anabilim Dalı])
  if info("program")!=""{cl(info("program"))}
  v(10pt)
  cl(degree)
  v(3cm)
  cl(meta.title,size:16pt,bold:true)
  v(2.5cm)
  cl([Tez Yazarı])
  cl(student,bold:true)
  v(6.5cm)
  cl([Danışman])
  cl(private("advisor"),bold:true)
  if named and info("coadvisor")!=""{
    v(12pt)
    cl([İkinci Danışman])
    cl(private("coadvisor"),bold:true)
  }
  v(1fr)
  cl([#up(info("month")) #info("year")])
  cl([ELAZIĞ])
  fresh()
  if final{
    school()
    cl([#info("department") Anabilim Dalı])
    if info("program")!=""{cl(info("program"))}
    cl(degree)
    v(15pt)
    line(length:100%,stroke:.5pt)
    grid(columns:(auto,auto,1fr),align:left+top,column-gutter:5pt,row-gutter:5pt,
      [Başlığı],[:],meta.title,
      [Yazarı],[:],student,
      [İlk Teslim Tarihi],[:],private("submission_date"),
      [Savunma Tarihi],[:],private("defense_date"))
    line(length:100%,stroke:.5pt)
    v(18pt)
    cl([TEZ ONAYI],bold:true,size:14pt)
    if named{
      if has("approval"){s("approval")}else{
        [Fırat Üniversitesi Fen Bilimleri Enstitüsü tez yazım kurallarına göre hazırlanan bu tez, jüri üyeleri tarafından değerlendirilmiş ve savunma sonucunda #if private("jury_vote")=="unanimous"{[OYBİRLİĞİ]}else if private("jury_vote")=="majority"{[OYÇOKLUĞU]} ile kabul edilmiştir.]
        v(10pt)
        let people=(private("advisor")+" | "+private("advisor_affiliation"),)+(
          if private("coadvisor")!=""{(private("coadvisor")+" | "+private("coadvisor_affiliation"),)}else{()}
        )+(private("chair"),)+private("committee").split("\n").filter(x=>x!="")
        let roles=([Danışman:],)+ (if private("coadvisor")!=""{([İkinci Danışman:],)}else{()})+([Başkan:],)
        grid(columns:(auto,1fr,3cm),align:left+top,column-gutter:5pt,row-gutter:12pt,
          [],[],align(center,[İmza]),
          ..range(calc.max(3+(if private("coadvisor")!=""{1}else{0}),if doctor{5+(if private("coadvisor")!=""{1}else{0})}else{3})).map(i=>{
            let parts=people.at(i,default:"").split(" | ")
            (roles.at(i,default:[Üye:]),block({
              set par(first-line-indent:0pt,justify:false,leading:2pt)
              parts.at(0,default:"")
              linebreak()
              parts.at(1,default:"")
              line(length:100%,stroke:.5pt)
            }),align(center,parts.at(2,default:"")))
          }).flatten())
        v(1fr)
        [Bu tez, Enstitü Yönetim Kurulunun #private("approval_date") tarihli toplantısında tescillenmiştir.]
        v(8pt)
        cl(private("director"),bold:true)
        cl([Enstitü Müdürü])
      }
    }else{[Kimlik bilgileri kör değerlendirme nüshasında çıkarılmıştır.]}
    fresh()
  }
  let title-front(t,outlined:true)={
    set heading(numbering:none)
    show heading:set text(size:16pt,weight:"bold")
    show heading:set block(above:0pt,below:24pt,sticky:true)
    align(center,heading(level:1,outlined:outlined,up(as-text(t))))
  }
  title-front([Beyan],outlined:false)
  if named{
    if has("ethics"){s("ethics")}else{[Fırat Üniversitesi Fen Bilimleri Enstitüsü tez yazım kurallarına uygun olarak hazırladığım “#meta.title” başlıklı tezimin içindeki bütün bilgilerin doğru olduğunu, bilgilerin üretilmesi ve sunulmasında bilimsel etik kurallarına uygun davrandığımı, kullandığım bütün kaynakları atıf yaparak belirttiğimi, maddi ve manevi desteği olan kurum ve kişileri belirttiğimi, burada sunduğum veri ve bilgileri unvan almak amacıyla daha önce kullanmadığımı beyan ederim.]}
    v(20pt)
    align(right,block({set par(first-line-indent:0pt,justify:false);private("defense_date");linebreak();student}))
  }else{[Kimlik bilgileri kör değerlendirme nüshasında çıkarılmıştır.]}
  if named and has("dedication"){
    fresh()
    align(center+horizon,s("dedication"))
  }
  fresh()
  set page(margin:(left:3.25cm,right:2.5cm,top:3cm,bottom:2.5cm))
  counter(page).update((if final{4}else{3})+(if named and has("dedication"){1}else{0}))
  set page(numbering:"i",footer:context align(center,text(size:10pt,counter(page).display("i"))),footer-descent:25%)
  title-front([Önsöz])
  if named{
    s("acknowledgements")
    if info("funding")!=""{parbreak();info("funding")}
    v(12pt)
    align(right,block({set par(first-line-indent:0pt,justify:false);student;linebreak();[ELAZIĞ, #info("year")]}))
  }else{[Kimlik bilgileri kör değerlendirme nüshasında çıkarılmıştır.]}
  fresh()
  title-front([İçindekiler])
  let app-title(n)=[Ek-#n:]
  {
    set par(first-line-indent:0pt,leading:front-lead,spacing:front-lead,justify:false)
    align(right,[Sayfa])
    line(length:100%,stroke:.5pt)
    show outline.entry:e=>link(e.element.location(),block(width:100%,above:0pt,below:front-lead,inset:(left:if e.element.numbering==none{if e.level==1{0pt}else{1cm}}else{(e.level - 1)*5mm}),{
      let k=e.element
      let t=if e.level==1{strong(up(as-text(k.body)))}else{k.body}
      [#if k.numbering!=none{e.prefix()} #t #box(width:1fr,repeat[.]) #e.page()]
    }))
    outline(title:none,depth:3,target:heading.where(outlined:true))
  }
  let summary(en:false)={
    title-front(if en{[Abstract]}else{[Özet]})
    line(length:100%,stroke:.5pt)
    cl(if en{info("title_en")}else{meta.title},size:14pt)
    v(6pt)
    cl(student,bold:true)
    v(6pt)
    cl(if en{degree-en}else{degree})
    cl(if en{[Fırat University]}else{[Fırat Üniversitesi]},bold:true)
    cl(if en{[Graduate School of Natural and Applied Sciences]}else{[Fen Bilimleri Enstitüsü]})
    cl(if en{[Department of #info("department_en")]}else{[#info("department") Anabilim Dalı]})
    if info(if en{"program_en"}else{"program"})!=""{cl(info(if en{"program_en"}else{"program"}))}
    cl(if en{[#info("month_en") #info("year"), Pages: #info("front_pages") + #info("main_pages")]}else{[#info("month") #info("year"), Sayfa: #info("front_pages") + #info("main_pages")]})
    line(length:100%,stroke:.5pt)
    v(8pt)
    set par(first-line-indent:if en{0pt}else{(amount:1cm,all:true)},justify:true,leading:front-lead,spacing:front-lead+(if en{6pt}else{0pt}))
    s(if en{"abstract-en"}else{"abstract"})
    v(8pt)
    let words=if en{meta.keywords_en_list}else{meta.keywords_list}
    if words.len()>0{set par(first-line-indent:0pt);[#strong(if en{[Keywords:]}else{[Anahtar Kelimeler:]}) #words.join(", ")]}
  }
  if s("abstract") not in (none,[],[ ]) or meta.keywords_list.len()>0 {
    fresh()
    summary()
  }
  if s("abstract-en") not in (none,[],[ ]) or meta.keywords_en_list.len()>0 {
    fresh()
    {set text(lang:"en");summary(en:true)}
  }
  context{
    for (t,k) in (([Şekiller Listesi],image),([Tablolar Listesi],table)){
      if query(figure.where(kind:k,outlined:true)).len()>0{
        fresh()
        title-front(t)
        set par(first-line-indent:0pt,justify:false,leading:front-lead,spacing:front-lead)
        align(right,[Sayfa])
        line(length:100%,stroke:.5pt)
        outline(title:none,target:figure.where(kind:k))
      }
    }
    let appmarks=query(<firat-appendix-entry>)
    if appmarks.len()>0{
      fresh()
      title-front([Ekler Listesi])
      align(right,[Sayfa])
      line(length:100%,stroke:.5pt)
      for m in appmarks{
        set par(first-line-indent:0pt,leading:front-lead,justify:false)
        [#link(m.location(),m.value) #box(width:1fr,repeat[.]) #counter(page).at(m.location()).first()]
      }
    }
  }
  if has("symbols") or has("abbreviations"){
    fresh()
    title-front([Simgeler ve Kısaltmalar])
    set par(first-line-indent:0pt,leading:front-lead)
    if has("symbols"){strong[Simgeler];line(length:100%,stroke:.5pt);s("symbols")}
    if has("abbreviations"){strong[Kısaltmalar];line(length:100%,stroke:.5pt);s("abbreviations")}
  }
  fresh()
  counter(page).update(1)
  set text(size:11pt)
  set par(justify:true,leading:main-lead,spacing:main-lead,first-line-indent:(amount:1cm,all:true))
  set page(numbering:"1",footer:context{
    if not query(<firat-chapter>).any(x=>x.location().page()==here().page()){align(center,text(size:10pt,counter(page).display("1")))}
  })
  let chapter()={
    fresh()
    [#metadata(none)<firat-chapter>]
    counter(figure.where(kind:image)).update(0)
    counter(figure.where(kind:table)).update(0)
    counter(math.equation).update(0)
  }
  let app=state("firat-app",false)
  counter(heading).update(0)
  set heading(numbering:"1.1.")
  set figure(numbering:n=>[#counter(heading).get().first().#n],gap:10pt)
  show figure.where(kind:table):set figure(supplement:[Tablo])
  show figure.where(kind:image):set figure(supplement:[Şekil])
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure:set block(above:24pt,below:24pt)
  show figure.caption:c=>block(width:100%,sticky:c.kind==table,{
    set text(size:10pt)
    set par(first-line-indent:0pt,leading:1.5pt,spacing:1.5pt,justify:false)
    let title=[#strong[#c.supplement #c.counter.display(c.numbering).] #h(5pt)#c.body]
    context {
      if measure(title,width:152.5mm).width < 152.5mm{align(center,title)}else{
        set par(hanging-indent:1.7cm,justify:true)
        title
      }
    }
  })
  show table.cell:set text(size:10pt)
  show table.cell:set par(first-line-indent:0pt,leading:1.5pt,spacing:1.5pt,justify:false)
  set table(align:left+top,inset:4pt)
  show figure.where(kind:table):f=>context {
    let t=f.body.fields().at("children",default:(f.body,)).first()
    let hd=t.fields().at("children",default:()).first(default:none)
    if f.caption==none or hd==none or hd.func()!=table.header or not oni-exceeds-page(t,share:.9){f}else{
      let n=t.columns.len()
      let w=if t.columns.all(x=>x==auto){152.5mm}else{measure(t,width:152.5mm).width}
      set table(stroke:(_,y)=>if y==0{(bottom:.5pt)})
      show table.cell:c=>context{
        let cont=c.y==0 and here().page()>f.location().page()
        let cap=if cont{block(width:w,above:0pt,below:0pt,{
          set text(size:10pt)
          set par(first-line-indent:0pt,leading:1.5pt,justify:false)
          let ch=counter(heading).at(f.location()).first()
          let num=f.caption.counter.at(f.location()).first()
          align(center,[#strong[Tablo #if app.at(f.location()){[E]}#ch.#num.] (Devamı)])
        })}else{[]}
        let gap=if cont{measure(cap,width:w).height+10pt}else{0pt}
        block(width:if t.columns.all(x=>x==auto){w*c.colspan/n}else{auto},above:0pt,below:0pt,{
          if c.y==0 and c.x==0{
            if cont{place(top+left,pdf.artifact(cap))}
            place(top+left,dy:gap,line(length:w,stroke:.7pt))
          }
          if cont{v(gap,weak:false)}
          c
        })
      }
      f
    }
  }
  set math.equation(numbering:n=>[(#counter(heading).get().first().#n)],supplement:[Denklem])
  show math.equation.where(block:true):set block(above:10pt,below:10pt)
  show math.equation.where(block:true):set align(left)
  show math.equation.where(block:true):set block(inset:(left:1cm))
  show footnote.entry:set text(size:9pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:1.5pt,spacing:1.5pt)
  {
    show heading.where(level:4):set heading(numbering:none,outlined:false)
    show heading.where(level:5):set heading(numbering:none,outlined:false)
    show heading:h=>{
      if h.level==1{chapter()}
      block(width:100%,above:if h.level==1{0pt}else{24pt},below:if h.level==1{24pt}else{12pt},sticky:true,{
        set text(size:if h.level==1{16pt}else if h.level==2{12pt}else{11pt},weight:"bold")
        set par(first-line-indent:0pt,leading:1.5pt,justify:false)
        if h.level==1{
          grid(columns:(1cm,1fr),align:left+top,
            numbering(h.numbering,..counter(heading).at(h.location())),up(as-text(h.body)))
        }else{
          [#if h.numbering!=none{numbering(h.numbering,..counter(heading).at(h.location()))} #h.body]
        }
      })
    }
    s("body")
  }
  let endtitle(t,hidden:true)={
    if hidden{chapter()}else{fresh()}
    set heading(numbering:none)
    show heading:set text(size:16pt,weight:"bold")
    show heading:set block(above:0pt,below:24pt,sticky:true)
    heading(level:1,up(as-text(t)))
  }
  if has("bibliography") or has("bib_manual"){
    endtitle([Kaynaklar])
    set text(size:10pt)
    set par(first-line-indent:0pt,leading:front-lead,spacing:front-lead+6pt,justify:true)
    if has("bibliography"){render-bib(s("bibliography"),size:10pt,leading:front-lead,entry-spacing:6pt,hanging-indent:1.25cm)}else{s("bib_manual")}
  }
  if has("appendix"){
    endtitle([Ekler],hidden:false)
    app.update(true)
    counter(heading).update(0)
    set text(size:10pt)
    set par(first-line-indent:(amount:1cm,all:true),leading:front-lead,spacing:front-lead)
    set heading(numbering:"Ek-1:",outlined:false)
    set figure(numbering:n=>[E#counter(heading).get().first().#n])
    set math.equation(numbering:n=>[(E#counter(heading).get().first().#n)])
    show heading.where(level:1):h=>{
      let n=counter(heading).at(h.location()).first()
      if n>1{fresh()}
      counter(figure.where(kind:image)).update(0)
      counter(figure.where(kind:table)).update(0)
      counter(math.equation).update(0)
      [#metadata([#app-title(n) #h.body])<firat-appendix-entry>]
      block(width:100%,above:0pt,below:12pt,sticky:true,strong([#app-title(n) #h.body]))
    }
    s("appendix")
  }
  if named and (has("cv") or has("vita")){
    fresh()
    set page(numbering:none,footer:none)
    set text(size:10pt)
    set heading(numbering:none,outlined:false)
    heading(level:1)[ÖZGEÇMİŞ]
    align(right,strong(student))
    set par(first-line-indent:0pt,leading:front-lead)
    if private("orcid")!=""{[*ORCID:* #private("orcid")];parbreak()}
    if has("cv"){s("cv")}
    if has("vita") and s("vita")!=s("cv"){
      if has("cv"){parbreak()}
      s("vita")
    }
  }
}
