#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let g(k,d:"")=str(meta.at(k,default:d))
  let s(k)=slots.at(k,default:none)
  let has(k)=s(k) not in (none,[])
  let named=not meta.is_blind
  let names=if named{meta.authors.map(a=>a.name).join(", ")}else{""}
  let phd=g("degree_type",d:"master")=="doctor"
  let degree=if phd{[DOKTORA TEZİ]}else{[YÜKSEK LİSANS TEZİ]}
  let degree-en=if phd{[Doctor of Philosophy Thesis]}else{[Master of Science Thesis]}
  let up(x)=upper(x.replace("i","İ").replace("ı","I"))
  let upc(c)=if c.has("text"){up(c.text)}else if c.has("children"){c.children.map(upc).join()}else{upper(c)}
  let titlecase(c)=if c.has("text"){
    c.text.split(" ").enumerate().map(((i,w))=>if w==""{w}else if i>0 and lower(w) in ("ve","veya","ile","ya","da","de","için","gibi"){lower(w)}else{up(w.clusters().first())+w.clusters().slice(1).join()}).join(" ")
  }else if c.has("children"){c.children.map(titlecase).join()}else{c}
  let next()=pagebreak(weak:true)
  let led=8.7pt
  set document(title:meta.title,author:if named{meta.authors.map(a=>a.name)}else{()})
  set text(font:latin-serif,size:12pt,lang:"tr",fill:black,top-edge:1em,bottom-edge:0pt)
  set page(paper:"a4",margin:(x:35mm,y:25mm),numbering:none)
  set par(first-line-indent:0pt,justify:true,leading:led,spacing:led+6pt)
  let centerline(c,size:12pt,weight:"regular")=block(width:100%,above:0pt,below:0pt,align(center,text(size:size,weight:weight,c)))
  let school(size:14pt)={
    set par(leading:16pt,spacing:16pt)
    stack(dir:ttb,spacing:16pt,centerline([T.C.],size:size,weight:"bold"),centerline([YILDIZ TEKNİK ÜNİVERSİTESİ],size:size,weight:"bold"),centerline([FEN BİLİMLERİ ENSTİTÜSÜ],size:size,weight:"bold"))
  }
  {
    set par(justify:false,leading:16pt,spacing:16pt)
    v(6pt)
    school()
    place(top+center,dy:140pt,block(width:100%,height:62pt,align(center+bottom,centerline(up(meta.title),size:15pt,weight:"bold"))))
    place(top+center,dy:207pt,block(width:100%,height:80pt,align(center+horizon,{set par(leading:7pt,spacing:7pt);centerline(names,size:17pt,weight:"bold")})))
    place(top+center,dy:317pt,block(width:100%,{
      stack(dir:ttb,spacing:16pt,centerline(degree,size:14pt),centerline(g("department"),size:14pt),centerline(g("program"),size:14pt))
      v(44pt)
      if named{
        stack(dir:ttb,spacing:16pt,centerline([Danışman],size:14pt),centerline(g("advisor"),size:14pt))
        if g("coadvisor")!=""{
          v(44pt)
          stack(dir:ttb,spacing:16pt,centerline([İkinci Danışman],size:14pt),centerline(g("coadvisor"),size:14pt))
        }
      }
    }))
    place(top+center,dy:614pt,centerline(g("date_month"),size:14pt))
    next()
  }
  metadata("ytu-count")
  counter(page).update(1)
  set page(numbering:"i",footer:none)
  if named{
    if has("approval"){s("approval")}else{
      v(5pt)
      school()
      v(15pt)
      centerline(up(meta.title),size:14pt,weight:"bold")
      v(22pt)
      [#names tarafından hazırlanan tez çalışması #g("defense_date") tarihinde aşağıdaki jüri tarafından Yıldız Teknik Üniversitesi Fen Bilimleri Enstitüsü #g("department"), #g("program") #strong(degree) olarak #g("verdict") kabul edilmiştir.]
      v(20pt)
      let advisor(colabel,who,inst)=align(center,stack(dir:ttb,spacing:2pt,who,inst,colabel))
      grid(columns:(1fr,1fr),column-gutter:12pt,align:center+top,
        advisor([Danışman],g("advisor"),[Yıldız Teknik Üniversitesi]),
        if g("coadvisor")!=""{advisor([İkinci Danışman],g("coadvisor"),g("coadvisor_institution"))}else{[]})
      v(20pt)
      strong[Jüri Üyeleri]
      v(7pt)
      let members=g("committee").split("\n").filter(x=>x!="")
      for i in range(if phd{5}else{3}){
        let m=members.at(i,default:"").split("|")
        block(width:100%,above:0pt,below:12pt,stack(dir:ttb,spacing:6pt,m.first(default:""),m.at(1,default:"")))
      }
    }
    next()
    v(130pt)
    if has("declaration"){s("declaration")}else{
      [Danışmanım #g("advisor") sorumluluğunda tarafımca hazırlanan “#meta.title” başlıklı çalışmada veri toplama ve veri kullanımında gerekli yasal izinleri aldığımı, diğer kaynaklardan aldığım bilgileri ana metin ve referanslarda eksiksiz gösterdiğimi, araştırma verilerine ve sonuçlarına ilişkin çarpıtma ve/veya sahtecilik yapmadığımı, çalışmam süresince bilimsel araştırma ve etik ilkelerine uygun davrandığımı beyan ederim.]
      parbreak()
      if g("ai_use")=="no"{
        [Bu tez çalışmasının kavramsallaştırılması, planlanması, yürütülmesi, değerlendirilmesi ve metnin yazım süreci dâhil olmak üzere hiçbir aşamasında Üretken Yapay Zekâ teknolojilerinden yararlanılmamış, çalışma tamamen kendi özgün çabamla gerçekleştirilmiştir.]
      }else if g("ai_use")=="yes"{
        [Bu tez çalışması sürecinde, tez sahibinin kontrolü altında #g("ai_purpose") amacıyla Üretken Yapay Zekâ (ÜYZ) araçlarından #g("ai_tools") kullanılmıştır.]
        parbreak()
        [ÜYZ araçlarının yanlış veya gerçek dışı bilgi (halüsinasyon) üretebilme riski taşıdığının farkında olduğumu, bu araçlardan elde edilen tüm çıktıları doğruluk, bütünlük, güvenilirlik ve etik standartlar açısından dikkatle kontrol ettiğimi beyan ederim.]
        parbreak()
        [ÜYZ kullanımı hiçbir aşamada yazarın entelektüel katkısının, bilimsel muhakemesinin ve özgün fikir üretiminin yerine geçmemiştir. Tez çalışmasında yer alan tüm bilgi, veri, analiz, iddia ve referansların doğruluğu, güncelliği ve bilimsel geçerliliğine ilişkin sorumluluk tamamen tarafıma aittir.]
      }
      parbreak()
      [Beyanımın aksinin tespiti hâlinde doğabilecek her türlü idari ve hukuki sorumluluğu kabul ederim.]
      align(right,names)
    }
    next()
    if has("funding"){
      place(bottom+left,block(width:100%,{set par(leading:1.8pt,spacing:1.8pt);s("funding")}))
      v(1pt,weak:false)
      next()
    }
    if has("dedication"){
      place(right+horizon,emph(s("dedication")))
      v(1pt,weak:false)
      next()
    }
  }
  let footer(roman:true)=context {
    let start=query(metadata.where(value:if roman{"ytu-count"}else{"ytu-body"})).first().location().page()
    let n=here().page()-start+1
    align(center,text(size:12pt,if roman{numbering("i",n)}else{str(n)}))
  }
  set page(footer:footer(),footer-descent:4mm)
  set heading(numbering:none)
  show heading:set text(weight:"bold",size:12pt)
  let head(title,num:none,outlined:true,level:1)={
    if num!=none{
      block(width:100%,above:0pt,below:0pt,align(right,text(size:30pt,weight:"bold",num)))
    }
    block(width:100%,above:0pt,below:0pt,align(right,text(size:17.5pt,weight:"bold",title)))
    line(length:100%,stroke:.6pt)
  }
  let front(title,outlined:true)={
    next()
    v(51pt,weak:false)
    show heading:h=>block(width:100%,above:0pt,below:56pt,sticky:true,head(upc(h.body)))
    heading(level:1,outlined:outlined,title)
  }
  if named and has("acknowledgements"){
    front([TEŞEKKÜR],outlined:false)
    s("acknowledgements")
    align(right,names)
  }
  context if query(heading.where(outlined:true)).len()>0{
    front([İÇİNDEKİLER],outlined:false)
    set par(leading:1.8pt,spacing:7.8pt)
    show outline.entry:e=>link(e.element.location(),block(width:100%,above:0pt,below:7.8pt,inset:(left:(e.level - 1)*.5cm),{
      set text(weight:if e.level==1{"bold"}else{"regular"})
      [#e.prefix() #if e.level==1{upc(e.body())}else{titlecase(e.body())} #box(width:1fr,if e.level>1{repeat[.]}else{[]}) #e.page()]
    }))
    outline(title:none,depth:3,indent:auto)
  }
  for (k,t) in (("symbols",[SİMGE LİSTESİ]),("abbreviations",[KISALTMA LİSTESİ])){
    if has(k){front(t);{set par(leading:1.8pt,spacing:7.8pt);s(k)}}
  }
  let listing(t,kind)=context if query(figure.where(kind:kind,outlined:true)).len()>0{
    front(t)
    set par(leading:1.8pt,spacing:7.8pt)
    outline(title:none,target:figure.where(kind:kind,outlined:true))
  }
  listing([ŞEKİL LİSTESİ],image)
  listing([TABLO LİSTESİ],table)
  if has("maps"){front([HARİTA LİSTESİ]);s("maps")}
  let abs(en:false)={
    front(if en{[ABSTRACT]}else{[ÖZET]})
    centerline(if en{g("title_en",d:meta.title)}else{meta.title},size:16pt,weight:"bold")
    v(14.7pt)
    if named{centerline(names);v(14.7pt)}
    centerline(g(if en{"department_en"}else{"department"}))
    v(7.8pt)
    centerline(if en{degree-en}else if phd{[Doktora Tezi]}else{[Yüksek Lisans Tezi]})
    v(27.6pt)
    if named{
      centerline([#if en{[Supervisor:]}else{[Danışman:]} #g(if en{"advisor_en"}else{"advisor"},d:g("advisor"))])
      if g("coadvisor")!=""{v(14.7pt);centerline([#if en{[Co-supervisor:]}else{[İkinci Danışman:]} #g(if en{"coadvisor_en"}else{"coadvisor"},d:g("coadvisor"))])}
    }
    v(41.4pt)
    s(if en{"abstract-en"}else{"abstract"})
    let keys=if en{meta.keywords_en_list}else{meta.keywords_list}
    if keys!=(){block([#strong(if en{[Keywords:]}else{[Anahtar Kelimeler:]}) #keys.join(", ")])}
    v(25pt)
    centerline(if en{[YILDIZ TECHNICAL UNIVERSITY]}else{[YILDIZ TEKNİK ÜNİVERSİTESİ]},weight:"bold")
    centerline(if en{[GRADUATE SCHOOL OF SCIENCE AND ENGINEERING]}else{[FEN BİLİMLERİ ENSTİTÜSÜ]},weight:"bold")
  }
  if has("abstract"){abs()}
  if has("abstract-en"){abs(en:true)}
  next()
  set page(numbering:"1",footer:footer(roman:false),header:context{counter(footnote).update(0)})
  counter(page).update(1)
  metadata("ytu-body")
  counter(heading).update(0)
  let ch=state("ytu-chapter","")
  let num(n)={let c=ch.get();if c==""{str(n)}else{[#c.#n]}}
  let reset(c)={
    ch.update(c)
    counter(figure.where(kind:image)).update(0)
    counter(figure.where(kind:table)).update(0)
    counter(math.equation).update(0)
  }
  set figure(numbering:num,gap:6pt)
  show figure.where(kind:table):set figure(supplement:[Tablo])
  show figure.where(kind:image):set figure(supplement:[Şekil])
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.caption:set par(first-line-indent:0pt,leading:1.8pt,spacing:1.8pt,justify:false)
  show figure.caption:it=>block(width:100%,sticky:true,align(center,context {
    let n=it.counter.display(it.numbering)
    [#strong[#it.supplement #n] #it.body]
  }))
  show figure:set block(above:12pt,below:12pt)
  set table(align:left+top,stroke:.5pt)
  show table.cell:set text(size:12pt)
  show table.cell:set par(first-line-indent:0pt,leading:2pt,spacing:2pt)
  show table:t=>{
    if t.columns.len()>6{show table.cell:set text(size:10pt);t}else{t}
  }
  show figure.where(kind:table):f=>context {
    let t=f.body.fields().at("children",default:(f.body,)).first()
    let hd=t.fields().at("children",default:()).first(default:none)
    if ch.get().clusters().first(default:"") in ("A","B","C","D","E","F","G","H","I","J","K","L","M","N","O","P","Q","R","S","T","U","V","W","X","Y","Z") or f.caption==none or hd==none or hd.func()!=table.header or not oni-exceeds-page(t,share:1){f}else{
      let n=t.columns.len()
      let equal=t.columns.all(x=>x==auto)
      let available=140mm
      let w=if equal{available}else{measure(t,width:available).width}
      // The continued caption is part of the repeated native header; the top rule is immediately below it.
      set table(stroke:(_,y)=>if y==0{(bottom:.5pt)}else{.5pt})
      show table.cell:c=>context {
        let head=c.y==0
        let continued=head and here().page()>f.location().page()
        let cap=if continued{
          let n=[#ch.at(f.location()).#f.caption.counter.at(f.location()).first()]
          block(width:w,above:0pt,below:0pt,align(center,{
            set text(size:12pt)
            set par(first-line-indent:0pt,leading:1.8pt,spacing:1.8pt,justify:false)
            [#strong[Tablo #n] #f.caption.body (devamı)]
          }))
        }else{[]}
        let gap=if continued{measure(cap,width:w).height+6pt}else{0pt}
        block(width:if equal{w*c.colspan/n}else{auto},above:0pt,below:0pt,{
          if head and c.x==0{
            if continued{place(top+left,pdf.artifact(cap))}
            place(top+left,dy:gap,line(length:w,stroke:.9pt))
            if equal{
              // Draw only the header-cell sides below the continued title.
              let ht=calc.max(..hd.children.map(x=>measure(if x.func()==table.cell{x.body}else{x},width:w/n - 8.4pt).height))+8.4pt
              for k in range(n+1){place(top+left,dx:k*w/n,dy:gap,line(start:(0pt,0pt),end:(0pt,ht),stroke:.5pt))}
            }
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
      next()
      v(51pt,weak:false)
      let n=counter(heading).at(h.location()).first()
      reset(str(n))
      block(width:100%,above:0pt,below:66pt,sticky:true,head(upc(h.body),num:str(n)))
    }
    show heading.where(level:2):h=>block(above:led+14pt,below:led+4pt,sticky:true,text(size:14pt,weight:"bold",[#numbering(h.numbering,..counter(heading).at(h.location())) #titlecase(h.body)]))
    show heading.where(level:3):h=>block(above:led+6pt,below:led+6pt,sticky:true,h)
    show heading.where(level:4):h=>block(above:led+6pt,below:led+6pt,sticky:true,h)
    show heading.where(level:5):h=>block(above:led+6pt,below:led+6pt,sticky:true,strong([• #h.body]))
    show heading.where(level:6):h=>block(above:led+6pt,below:led+6pt,sticky:true,strong([• #h.body]))
    s("body")
  }
  if has("bib_manual") or has("bibliography"){
    front([KAYNAKÇA])
    if has("bibliography"){render-bib(s("bibliography"),size:12pt,leading:1.8pt,entry-spacing:7.8pt,hanging-indent:1cm)}else{s("bib_manual")}
  }
  if has("appendix"){
    next()
    counter(heading).update(0)
    set heading(numbering:"A")
    show heading.where(level:1):h=>{
      next()
      v(5pt,weak:false)
      let n=counter(heading).at(h.location()).first()
      reset(numbering("A",n))
      block(width:100%,above:0pt,below:66pt,sticky:true,head(upc(h.body),num:numbering("A",n)))
    }
    show heading.where(level:2):set heading(outlined:false,numbering:none)
    show heading.where(level:3):set heading(outlined:false,numbering:none)
    show heading.where(level:4):set heading(outlined:false,numbering:none)
    let a=s("appendix")
    let ns=if a.has("children"){a.children}else{(a,)}
    if not ns.any(x=>x.func()==heading and x.fields().at("depth",default:x.fields().at("level",default:1))==1){heading(level:1)[Ek]}
    a
  }
  if named and has("publications"){
    front([TEZDEN ÜRETİLMİŞ YAYINLAR])
    set heading(outlined:false,numbering:none)
    show heading:h=>block(above:18pt,below:6pt,strong(h.body))
    s("publications")
  }
}
