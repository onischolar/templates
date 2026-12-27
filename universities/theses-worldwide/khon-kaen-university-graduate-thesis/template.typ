#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  let get(k,d:"")={let x=meta.at(k,default:d);if x==none{d}else{x}}
  let s(k)=slots.at(k,default:none)
  let has(x)=x not in (none,"",[],[ ])
  let named=not meta.is_blind
  let en=meta.lang_code!="th"
  let tr(a,b)=if en{b}else{a}
  let choose(k,d)=if has(get(k)){get(k)}else{d}
  let private(k,d:"")=if named{choose(k,d)}else{""}
  let candidate=if named and meta.authors.len()>0{meta.authors.first().name}else{""}
  let name-th=private("name_th",d:if en{""}else{candidate})
  let name-en=private("name_en",d:if en{candidate}else{""})
  let title-th=choose("title_th",if en{""}else{meta.title})
  let title-en=choose("title_en",if en{meta.title}else{meta.at("title_en",default:"")})
  let degree=get("degree",d:"master")
  let independent=degree=="independent"
  let kind-th=if independent{[รายงานการศึกษาอิสระ]}else{[วิทยานิพนธ์]}
  let kind-en=if independent{[Independent Study]}else{[Thesis]}
  let article=if independent{[An]}else{[A]}
  let award-th=choose("award_th",if degree=="doctor"{[ปรัชญาดุษฎีบัณฑิต]}else{[วิทยาศาสตรมหาบัณฑิต]})
  let award-en=choose("award_en",if degree=="doctor"{[Doctor of Philosophy]}else{[Master of Science]})
  let fs=tr(16pt,12pt)
  let hs=tr(16pt,14pt)
  let lead=tr(3.2pt,8.7pt)
  let pitch=fs+lead
  let small=tr(2.4pt,2pt)
  let thai-letters=("ก","ข","ค","ง","จ","ฉ","ช","ซ","ฌ","ญ","ฎ","ฏ","ฐ","ฑ","ฒ","ณ","ด","ต","ถ","ท","ธ","น","บ","ป","ผ","ฝ","พ","ฟ","ภ","ม","ย","ร","ล","ว","ศ","ษ","ส","ห","ฬ","อ","ฮ")
  let thai-number(n)={
    let j=calc.max(0,n - 1)
    thai-letters.at(calc.rem(j,thai-letters.len()))*int(calc.floor(j/thai-letters.len())+1)
  }
  let prelim=if en{"i"}else{thai-number}
  let suppress()=[#metadata("kku-suppress-folio")]
  let next()=pagebreak(weak:true)
  let folio(n)=context{
    if not query(metadata.where(value:"kku-suppress-folio")).any(m=>m.location().page()==here().page()){
      set text(size:fs,top-edge:fs,bottom-edge:0pt)
      align(right,counter(page).display(n))
    }
  }
  let continuation=block({tr([(ต่อ)],[(Cont.)]);v(4pt)})
  show: oni-academic-defaults.with(continued:(none,continuation,continuation),repeat-caption:true,mark-first:false)
  set document(title:meta.title,author:if has(candidate){(candidate,)}else{()})
  // Graduate handbook 2569 (2026), 2.4: TH Sarabun New throughout a Thai thesis; an English one may use Times New Roman.
  set text(font:if en{latin-serif}else{("TH Sarabun New",)+latin-serif},size:fs,top-edge:fs,bottom-edge:0pt,lang:tr("th","en"),region:tr("TH","GB"),fill:black)
  set page(paper:"a4",margin:(left:1.5in,right:1in,top:1.5in,bottom:1in),header:none,footer:none,numbering:none,header-ascent:1in)
  set par(first-line-indent:(amount:1.25cm,all:true),leading:lead,spacing:lead,justify:true)
  let logo()={
    if named and has(s("cover-logo")){
      show figure:set figure(numbering:none,outlined:false)
      show figure.caption:none
      show image:set image(width:11mm,height:18mm,fit:"contain")
      show figure:f=>{let p=oni-parts(f);if p==none{f}else{p.body}}
      s("cover-logo")
    }else{v(18mm)}
  }
  let titlepage(th:false,outer:false)={
    set text(size:18pt,top-edge:18pt,bottom-edge:0pt,weight:"bold",lang:if th{"th"}else{"en"})
    set par(leading:3pt,spacing:3pt,first-line-indent:0pt,justify:false)
    align(center,{
      if outer{logo();v(4mm)}
      if outer{
        if has(title-th){title-th;linebreak()}
        if has(title-en){upper(title-en)}
      }else if th{title-th}else{upper(title-en)}
      v(1fr)
      if th{name-th}else{upper(name-en)}
      v(1fr)
      set text(size:16pt,top-edge:16pt,bottom-edge:0pt)
      if th{
        if outer{[#kind-th เพื่อปริญญา #award-th]}else{[#kind-th นี้เป็นส่วนหนึ่งของการศึกษาตามหลักสูตร #award-th]}
        linebreak()
        [บัณฑิตวิทยาลัย มหาวิทยาลัยขอนแก่น]
        linebreak()
        get("year_be")
      }else{
        if outer{upper([#article #kind-en for the Degree of #award-en])}else{upper([#article #kind-en submitted in partial fulfillment of the requirements for the degree of #award-en])}
        linebreak()
        [GRADUATE SCHOOL KHON KAEN UNIVERSITY]
        linebreak()
        get("year")
      }
    })
  }
  titlepage(th:not en,outer:true)
  next()
  titlepage(th:true)
  next()
  titlepage(th:false)
  next()
  {
    set par(first-line-indent:0pt,leading:small,spacing:small,justify:false)
    align(center,{
      logo()
      v(6pt)
      text(size:hs,top-edge:hs,weight:"bold",tr([ใบรับรอง#kind-th],[#upper(kind-en) APPROVAL]))
      linebreak()
      strong(tr([มหาวิทยาลัยขอนแก่น],[KHON KAEN UNIVERSITY]))
      linebreak()
      tr(award-th,upper(award-en))
    })
    v(pitch)
    grid(columns:(auto,1fr),align:(left+top,left+top),column-gutter:8pt,row-gutter:small,
      strong(tr([ชื่อเรื่อง:],[#kind-en Title:])),tr(title-th,title-en),
      strong(tr([ผู้เขียน:],[Author:])),tr(name-th,name-en))
    v(lead)
    strong(tr([คณะกรรมการสอบ#kind-th],[#kind-en Examination Committee]))
    if named and has(get("committee")){
      for item in get("committee").split(";") {block(width:100%,inset:(left:15mm),item)}
    }
    if has(s("approval")) and named{s("approval")}
    v(lead)
    strong(tr([อาจารย์ที่ปรึกษา#kind-th],[#kind-en Advisors:]))
    let signer(n,role)={
      block(width:100%,breakable:false,{
        v(20pt)
        align(center,line(length:75%,stroke:.5pt))
        align(center,if has(n){[(#n)]}else{[]})
        align(center,role)
      })
    }
    signer(private("advisor"),tr([อาจารย์ที่ปรึกษา],[Advisor]))
    if has(get("coadvisor")){signer(private("coadvisor"),tr([อาจารย์ที่ปรึกษาร่วม],[Co-advisor]))}
    v(pitch)
    if has(get("dean_faculty")){
      grid(columns:(1fr,1fr),column-gutter:6mm,align:(center+top,center+top),
        signer(private("dean_graduate"),tr([คณบดีบัณฑิตวิทยาลัย],[Dean, Graduate School])),signer(private("dean_faculty"),tr([คณบดีคณะ],[Dean, Faculty])))
    }else{signer(private("dean_graduate"),tr([คณบดีบัณฑิตวิทยาลัย],[Dean, Graduate School]))}
    v(lead)
    align(center,tr([ลิขสิทธิ์ของมหาวิทยาลัยขอนแก่น],[Copyright of Khon Kaen University]))
  }
  next()
  counter(page).update(1)
  set page(numbering:prelim,header:folio(prelim))
  set heading(numbering:"1.1.1.1",supplement:tr([บทที่],[Chapter]))
  show heading:set text(size:hs,top-edge:hs,bottom-edge:0pt,weight:"bold")
  show heading:set par(first-line-indent:0pt,leading:lead,spacing:lead,justify:false)
  show heading:set block(above:pitch,below:pitch,sticky:true,width:100%)
  show heading.where(level:1):set align(center)
  let front(t,c,listed:true)={
    next()
    suppress()
    heading(level:1,numbering:none,outlined:listed,t)
    c
  }
  let abstract-page(th,body)={
    next()
    suppress()
    set text(lang:if th{"th"}else{"en"})
    {
      set par(first-line-indent:0pt,leading:lead,spacing:lead,justify:false)
      if th{[#if has(name-th){[#name-th ]}#if has(get("year_be")){[#get("year_be"). ]}#strong(title-th). #award-th บัณฑิตวิทยาลัย มหาวิทยาลัยขอนแก่น.]}
      else{[#if has(name-en){[#name-en. ]}#if has(get("year")){[#get("year"). ]}#strong(title-en). #award-en #kind-en, Graduate School, Khon Kaen University.]}
      linebreak()
      if th{[#strong[อาจารย์ที่ปรึกษา:] #private("advisor_th",d:private("advisor"))]}
      else{[#strong[Thesis Advisors:] #private("advisor_en",d:private("advisor"))]}
    }
    v(pitch)
    let t=if th{tr([บทคัดย่อภาษาไทย],[ABSTRACT (IN THAI)])}else{tr([บทคัดย่อภาษาอังกฤษ],[ABSTRACT (IN ENGLISH)])}
    show heading.where(level:1):h=>block(width:100%,above:0pt,below:2*pitch,align(center,strong(if th{[บทคัดย่อ]}else{[ABSTRACT]})))
    heading(level:1,numbering:none,t)
    body
    let kw=if th{if not en{meta.keywords_list}else{()}}else{if meta.keywords_en_list.len()>0{meta.keywords_en_list}else if en{meta.keywords_list}else{()}}
    if kw.len()>0{parbreak();[#strong(if th{[คำสำคัญ:]}else{[Keywords:]}) #kw.join(", ")]}
  }
  let abs-th=if has(s("abstract-th")){s("abstract-th")}else if not en{s("abstract")}else{none}
  let abs-en=if has(s("abstract-en")){s("abstract-en")}else if en{s("abstract")}else{none}
  if has(abs-th){abstract-page(true,abs-th)}
  if has(abs-en){abstract-page(false,abs-en)}
  if named and has(s("dedication")){front(tr([คำอุทิศ],[DEDICATION]),align(center,s("dedication")))}
  if named and has(s("acknowledgements")){front(tr([กิตติกรรมประกาศ],[ACKNOWLEDGEMENTS]),{s("acknowledgements");v(pitch);align(right,tr(name-th,name-en))})}
  let appnum=if en{"A"}else{(..ns)=>{
    let n=ns.pos()
    if n.len()==1{thai-number(n.first())}else{thai-number(n.first())+"."+numbering("1.1",..n.slice(1))}
  }}
  let hnum(..ns)={
    let n=ns.pos()
    if n.len()==1 and en{numbering("I",n.first())}else{numbering("1.1.1.1",..n)}
  }
  set heading(numbering:hnum)
  let outline-rows(target,depth:none,chapters:false)={
    set par(first-line-indent:0pt,leading:lead,spacing:lead,justify:false)
    align(right,strong(tr([หน้า],[Page])))
    v(4pt)
    show outline.entry:e=>link(e.element.location(),block(width:100%,above:0pt,below:lead,inset:(left:if chapters{(e.level - 1)*5mm}else{0pt}),{
      grid(columns:(1fr,auto),column-gutter:5mm,align:(left+top,right+top),
        [#if chapters and e.level==1 and e.element.numbering!=none{if e.element.numbering==appnum{tr([ภาคผนวก],[APPENDIX])}else{tr([บทที่],[CHAPTER])};[ ]}#e.prefix() #if chapters and e.level==1{upper(e.body())}else{e.body()}],e.page())
    }))
    outline(title:none,target:target,depth:depth)
  }
  front(tr([สารบัญ],[TABLE OF CONTENTS]),outline-rows(heading.where(outlined:true),depth:2,chapters:true),listed:false)
  let listing(t,target)=context if query(target).len()>0{front(t,outline-rows(target))}
  listing(tr([สารบัญตาราง],[LIST OF TABLES]),figure.where(kind:table,outlined:true))
  listing(tr([สารบัญภาพ],[LIST OF FIGURES]),figure.where(kind:image,outlined:true))
  if has(s("abbreviations")){front(tr([รายการสัญลักษณ์และคำย่อ],[LIST OF ABBREVIATIONS]),s("abbreviations"))}
  next()
  counter(page).update(1)
  set page(numbering:"1",header:folio("1"))
  counter(heading).update(0)
  show heading.where(level:1):h=>block(width:100%,above:0pt,below:2*pitch,sticky:true,align(center,{
    if h.numbering!=none{[#tr([บทที่],[CHAPTER]) #context counter(heading).display(h.numbering)];linebreak()}
    upper(h.body)
  }))
  set figure(numbering:"1",gap:4pt)
  show figure.where(kind:table):set figure(supplement:tr([ตารางที่],[Table]))
  show figure.where(kind:image):set figure(supplement:tr([ภาพที่],[Figure]))
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.caption:c=>block(width:100%,sticky:c.position==top,{
    set par(first-line-indent:0pt,leading:lead,spacing:lead,justify:false)
    grid(columns:(auto,1fr),column-gutter:5pt,align:(left+top,left+top),
      [#c.supplement #c.counter.display(c.numbering)],c.body)
    if c.position==top{v(4pt)}
  })
  set table(align:center+top)
  show table.cell:set par(first-line-indent:0pt,leading:small,spacing:small,justify:false)
  set math.equation(numbering:"(1)",supplement:tr([สมการ],[Equation]))
  show footnote.entry:set text(size:tr(12pt,10pt))
  show footnote.entry:set par(first-line-indent:0pt,leading:small,spacing:small)
  let groups(body)={
    let out=()
    let h=none
    let pre=()
    let tail=()
    let empty(x)=x in ([],[ ]) or x.func()==parbreak
    for x in body.at("children",default:(body,)){
      if x.func()==heading and x.fields().at("depth",default:x.fields().at("level",default:1))==1{
        let k=tail.enumerate().filter(p=>not empty(p.last())).last(default:none)
        let m=if k!=none and k.last().func()==(context []).func(){tail.slice(k.first())}else{()}
        if m.len()>0{tail=tail.slice(0,k.first())}
        if h!=none or tail.any(x=>not empty(x)){out.push((h,pre,tail))}
        h=x
        pre=m
        tail=()
      }else{tail.push(x)}
    }
    if h!=none or tail.len()>0{out.push((h,pre,tail))}
    out
  }
  let new-chapter()={
    next()
    suppress()
  }
  if has(s("body")){
    for (h,pre,b) in groups(s("body")){
      if h!=none{new-chapter();pre.join();h}
      b.join()
    }
  }
  if has(s("bibliography")) or has(s("bib_manual")){
    new-chapter()
    heading(level:1,numbering:none,tr([เอกสารอ้างอิง],[REFERENCES]))
    render-bib(s("bibliography"),size:fs,leading:lead,entry-spacing:lead,hanging-indent:1.25cm)
  }
  if has(s("appendix")){
    new-chapter()
    v(1fr)
    heading(level:1,numbering:none,tr([ภาคผนวก],[APPENDICES]))
    v(1fr)
    next()
    counter(heading).update(0)
    set heading(numbering:appnum,supplement:tr([ภาคผนวก],[Appendix]))
    show heading.where(level:1):h=>block(width:100%,sticky:true,above:0pt,below:2*pitch,align(center,[#tr([ภาคผนวก],[Appendix]) #context counter(heading).display(h.numbering)\ #h.body]))
    for (h,pre,b) in groups(s("appendix")){
      if h!=none{new-chapter();pre.join();h}
      b.join()
    }
  }
  if has(s("vita")) and named{new-chapter();heading(level:1,numbering:none,tr([ประวัติผู้เขียน],[VITAE]));s("vita")}
}
