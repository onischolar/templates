#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta:(:),slots:(:))={
  let get(k,d:"")={let x=meta.at(k,default:d);if x==none{d}else{x}}
  let s(k)=slots.at(k,default:none)
  let has(x)=x not in (none,"",[],[ ])
  let ar=meta.lang_code=="ar"
  let face(a)=if a{("Traditional Arabic",)+latin-serif}else{latin-serif}
  let tr(a,e)=if ar{a}else{e}
  let bare-app=[#tr([ملحق],[Appendix])#metadata("oni-bare-appendix")]
  let named=not meta.is_blind
  let private(k)=if named{get(k)}else{""}
  let blank(x)=if has(x){x}else{[—]}
  let candidate=if named and meta.authors.len()>0{meta.authors.first().name}else{""}
  let phd=get("degree",d:"master")=="doctor"
  let degree=if phd{tr([الدكتوراه],[doctoral degree])}else{tr([الماجستير],[master’s degree])}
  let fs=if ar{14pt}else{12pt}
  let single=fs*.15
  let lead=if not ar and get("spacing",d:"onehalf")=="double"{fs*1.3}else{fs*.725}
  let pitch=fs+lead
  let next()=pagebreak(weak:true)
  let startdir=if ar{rtl}else{ltr}
  show: oni-academic-defaults.with(continued:(none,tr([تابع الجدول],[Continued]),tr([تابع الجدول],[Continued])),repeat-caption:true,mark-first:true)
  set document(title:meta.title,author:if has(candidate){(candidate,)}else{()})
  set text(font:face(ar),size:fs,lang:tr("ar","en"),region:tr("EG","GB"),dir:startdir,fill:black,top-edge:fs,bottom-edge:0pt)
  set par(first-line-indent:0pt,leading:lead,spacing:lead,justify:true)
  let margins=(inside:3.5cm,outside:2cm,y:3cm)
  set page(paper:"a4",margin:margins,binding:tr(right,left),numbering:none,header:none,footer:none)
  let logo(k)={
    if named and has(s(k)){
      show figure:set figure(numbering:none,outlined:false)
      show figure.caption:none
      show image:set image(width:20mm,height:20mm,fit:"contain")
      show figure:f=>{let p=oni-parts(f);if p==none{f}else{p.body}}
      s(k)
    }else{v(20mm)}
  }
  let school-head()={
    set par(first-line-indent:0pt,leading:single,spacing:single,justify:false)
    grid(columns:(1fr,1fr),align:(start+top,end+top),column-gutter:1fr,
      align(start,block(width:45mm,align(center,{
        logo("cover-logo")
        linebreak()
        text(size:tr(10pt,8pt),weight:"bold",tr([جامعة أسيوط],[Assiut University]))
        if has(get("faculty")){linebreak();text(size:tr(10pt,8pt),weight:"bold",get("faculty"))}
      }))),
      if ar{logo("faculty-logo")}else{[]})
    v(4pt)
    line(length:100%,stroke:.6pt)
  }
  let sized(c,sz)={
    set text(size:sz,top-edge:sz,bottom-edge:0pt,weight:"bold")
    set par(first-line-indent:0pt,leading:sz*.25,spacing:sz*.25,justify:false)
    c
  }
  let supervisor-block(k,d,sz)={
    set text(size:sz,top-edge:sz,bottom-edge:0pt,weight:"bold")
    set par(leading:sz*.22,spacing:sz*.22)
    private(k)
    if has(private(d)){linebreak();text(size:sz - 2pt,private(d))}
  }
  let cover()={
    set par(first-line-indent:0pt,leading:single,spacing:single,justify:false)
    set text(weight:"bold")
    school-head()
    v(pitch)
    align(center,{
      sized(meta.title,tr(24pt,22pt))
      v(.3fr)
      text(size:tr(14pt,12pt),tr([رسالة],[Thesis]))
      v(lead)
      text(size:tr(16pt,14pt),tr([مقدمة استكمالاً لمتطلبات الحصول على درجة],[Submitted in partial fulfillment of the Requirements for the degree of]))
      linebreak()
      text(size:tr(16pt,14pt),degree)
      if has(get("field")){
        linebreak()
        tr([في],[In])
        linebreak()
        text(size:tr(16pt,14pt),get("field"))
      }
      v(1fr)
      text(size:tr(14pt,12pt),tr([إعداد],[By]))
      linebreak()
      text(size:tr(16pt,14pt),[#if has(private("qualification")){[#private("qualification") / ]}#candidate])
      v(lead)
      text(size:tr(14pt,12pt),tr([تحت إشراف],[Supervised by]))
      if has(private("co_supervisor")){
        grid(columns:(1fr,1fr),align:center+top,column-gutter:6mm,
          supervisor-block("supervisor","supervisor_details",tr(16pt,14pt)),
          supervisor-block("co_supervisor","co_details",tr(16pt,14pt)))
      }else{supervisor-block("supervisor","supervisor_details",tr(16pt,14pt))}
      v(1fr)
      text(size:tr(14pt,12pt),[#private("month_hijri")#if has(private("month_hijri")) and has(private("month_gregorian")){[ — ]}#private("month_gregorian")])
    })
  }
  // Separate outer-cover artwork; gold foil and brown/black covering are binder production,
  // while both published university sample title pages have black lettering on white.
  cover()
  pagebreak()
  // Unprinted physical leaf in the official document order.
  pagebreak()
  cover()
  next()
  let front-number(n)=if ar{
    let alphabet=("أ","ب","ج","د","هـ","و","ز","ح","ط","ي","ك","ل","م","ن","س","ع","ف","ص","ق","ر","ش","ت","ث","خ","ذ","ض","ظ","غ")
    let x=alphabet.at(n - 1,default:str(n))
    [(#x)]
  }else{[(#numbering("i",n))]}
  let prelim-footer= context align(center,text(size:tr(10pt,8pt),front-number(counter(page).get().first())))
  set page(numbering:n=>front-number(n),footer:prelim-footer)
  counter(page).update(2)
  let front-h(c,listed:true,sz:tr(18pt,16pt))={
    show heading:set align(center)
    show heading:set text(size:sz,weight:"bold")
    show heading:set block(above:0pt,below:pitch,sticky:true)
    heading(level:1,numbering:none,outlined:listed,c)
  }
  if named{
    metadata("assiut-approval")
    school-head()
    v(lead)
    align(center,{
      text(size:tr(20pt,18pt),weight:"bold",tr([نوقشت هذه الرسالة بعنوان],[The thesis entitled]))
      v(lead)
      sized(meta.title,tr(24pt,22pt))
      v(lead)
      text(size:tr(18pt,16pt),tr([والمقدمة من الباحث],[Submitted by]))
      linebreak()
      text(size:tr(18pt,16pt),weight:"bold",blank(candidate))
      linebreak()
      [#tr([وأجيزت بتاريخ],[Approved on]) #blank(private("approval_date"))]
    })
    v(pitch)
    if has(s("approval")){s("approval")}else{
      let sign(k)={
        block(width:100%,align(start,blank(private(k))))
      }
      grid(columns:(1.3fr,.7fr),align:(start+top,center+top),column-gutter:8mm,row-gutter:10mm,
        strong(tr([لجنة المناقشة والحكم على الرسالة],[Examination committee])),
        strong(tr([التوقيع بالاعتماد],[Approval signature])),
        sign("examiner1"),line(length:100%,stroke:.5pt),
        sign("examiner2"),line(length:100%,stroke:.5pt),
        sign("supervisor"),line(length:100%,stroke:.5pt),
        if has(private("co_supervisor")){sign("co_supervisor")}else{sign("examiner3")},line(length:100%,stroke:.5pt))
    }
    next()
    if has(s("dedication")){
      front-h(tr([الإهداء],[Dedication]),sz:tr(16pt,14pt))
      set text(weight:"bold")
      s("dedication")
      next()
    }
    if has(s("acknowledgements")){
      front-h(tr([شكر وتقدير],[Acknowledgements]),sz:tr(16pt,14pt))
      set text(weight:"bold")
      s("acknowledgements")
      next()
    }
  }
  let contents=tr([قائمة المحتويات],[TABLE OF CONTENTS])
  front-h(contents)
  {
    set par(first-line-indent:0pt,leading:single,spacing:single,justify:false)
    grid(columns:(1fr,auto),align:(start+top,end+top),strong(tr([الموضوع],[Contents])),strong(tr([الصفحة],[Page No.])))
    v(lead)
    context if named and query(metadata.where(value:"assiut-approval")).len()>0{
      let item=query(metadata.where(value:"assiut-approval")).first()
      link(item.location(),grid(columns:(1fr,auto),align:(start+top,end+top),[ #strong(tr([قرار لجنة المناقشة],[Approval of the examination committee])) #box(width:1fr,repeat[.])],front-number(counter(page).at(item.location()).first())))
    }
    show outline.entry:e=>link(e.element.location(),block(width:100%,above:0pt,below:single,inset:if ar{(right:(e.level - 1)*3mm)}else{(left:(e.level - 1)*3mm)},{
      grid(columns:(1fr,auto),align:(start+top,end+top),column-gutter:3pt,
        [#if e.level==1{strong([#e.prefix() #if e.element.body!=bare-app{e.body()}])}else{[#e.prefix() #e.body()]} #box(width:1fr,repeat[.])],e.page())
    }))
    outline(title:none,depth:4)
  }
  next()
  let listing(c,target,h)=context if query(target).len()>0{
    front-h(c)
    set par(first-line-indent:0pt,leading:single,spacing:single,justify:false)
    let row(a,b)=grid(columns:(1fr,24mm),align:(start+top,center+top),stroke:.5pt,inset:(x:4pt,top:4pt,bottom:7pt),a,b)
    row(strong(h),strong(tr([الصفحة],[Page number])))
    v(4pt)
    show outline.entry:e=>link(e.element.location(),row([#e.prefix() #e.body()],e.page()))
    outline(title:none,target:target)

    next()
  }
  listing(tr([قائمة الجداول],[List of tables]),figure.where(kind:table),tr([رقم الجدول وعنوانه],[Table No.]))
  listing(tr([قائمة الأشكال],[List of figures]),figure.where(kind:image),tr([رقم الشكل وعنوانه],[Fig. No.]))
  if has(s("abbreviations")){
    front-h(tr([قائمة المختصرات],[List of abbreviation]))
    s("abbreviations")
    next()
  }
  set page(numbering:"1",footer:context align(center,text(size:tr(10pt,8pt),counter(page).display("1"))))
  counter(page).update(1)
  counter(heading).update(0)
  let ordinals=("الأول","الثاني","الثالث","الرابع","الخامس","السادس","السابع","الثامن","التاسع","العاشر","الحادي عشر","الثاني عشر","الثالث عشر","الرابع عشر","الخامس عشر","السادس عشر","السابع عشر","الثامن عشر","التاسع عشر","العشرون")
  let arabic-numbering(..ns)={
    let nums=ns.pos()
    if nums.len()==1{[الفصل #ordinals.at(nums.first() - 1,default:str(nums.first()))]}else{numbering("1.1",..nums)}
  }
  set heading(numbering:if ar{arabic-numbering}else{"I.1.1"},supplement:if ar{none}else{[Chapter]})
  show heading:set text(weight:"bold")
  show heading:set block(above:pitch,below:lead,sticky:true)
  show heading.where(level:1):set text(size:tr(18pt,16pt))
  show heading.where(level:1):set align(center)
  show heading.where(level:2):set text(size:tr(16pt,14pt))
  show heading.where(level:3):h=>underline(h)
  show heading.where(level:4):h=>underline(h)
  let refnum=n=>[#counter(heading).get().first().#n]
  set figure(numbering:refnum,gap:single)
  show figure.where(kind:table):set figure(supplement:tr([جدول],[Table]))
  show figure.where(kind:image):set figure(supplement:tr([شكل],[Fig.]))
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.caption:c=>block(width:100%,sticky:c.position==top,{
    set text(size:fs)
    set par(first-line-indent:0pt,leading:single,spacing:single,justify:false)
    align(center,if c.position==top{underline([#if c.numbering!=none{[#c.supplement #c.counter.display(c.numbering): ]}#c.body])}else{strong([#if c.numbering!=none{[#c.supplement (#c.counter.display(c.numbering)): ]}#c.body])})
    if c.position==top{v(4pt)}
  })
  show: oni-figures.with(layout:p=>{
    if p.above{p.captions;p.body}else{p.body;p.captions}
    if p.note!=none{block(width:100%,above:single,align(start,text(size:10pt,p.note)))}
    p.footnotes
  })
  set table(stroke:.5pt,align:start+top,inset:3pt)
  show table.cell:set par(first-line-indent:0pt,leading:single,spacing:single,justify:false)
  set footnote.entry(separator:line(length:3.5cm,stroke:.5pt))
  show footnote.entry:set text(size:10pt)
  show footnote.entry:set par(leading:1.5pt,spacing:1.5pt,justify:true)
  set math.equation(numbering:n=>[(#counter(heading).get().first().#n)],supplement:tr([معادلة],[Equation]))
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
  let reset()={
    counter(figure.where(kind:table)).update(0)
    counter(figure.where(kind:image)).update(0)
    counter(math.equation).update(0)
  }
  if has(s("body")){
    for (i,(h,pre,b)) in groups(s("body")).enumerate(){
      if h!=none{
        reset()
        pre.join()
        h
      }
      b.join()
    }
  }
  if has(s("appendix")){
    next()
    {
      counter(heading).update(0)
      set heading(numbering:(..ns)=>if ns.pos().len()==1{[#tr([ملحق],[Appendix]) #numbering("A",ns.pos().first())]}else{numbering("A.1",..ns.pos())},supplement:none)
      show heading.where(level:1):h=>block(width:100%,sticky:true,align(center,context [#counter(heading).display(h.numbering) #if h.body!=bare-app{h.body}]))
      set figure(numbering:n=>[#numbering("A",counter(heading).get().first()).#n])
      set math.equation(numbering:n=>[(#numbering("A",counter(heading).get().first()).#n)])
      for (i,(h,pre,b)) in groups(s("appendix")).enumerate(){
        if i>0{next()}
        reset()
        pre.join()
        if h!=none{h}else{heading(level:1,bare-app)}
        b.join()
      }
    }
  }
  if has(s("bibliography")) or has(s("bib_manual")){
    next()
    front-h(tr([المراجع],[REFERENCES]),sz:fs)
    set text(weight:"regular")
    set par(first-line-indent:0pt,leading:single,spacing:fs+single*2,justify:true)
    render-bib(s("bibliography"),size:fs,leading:single,entry-spacing:fs+single*2,hanging-indent:0pt)
  }
  let summary(other:false)={
    let a=if other{s("abstract-other")}else{s("abstract")}
    if has(a){
      next()
      let local=if other{not ar}else{ar}
      set text(font:face(local),lang:if local{"ar"}else{"en"},dir:if local{rtl}else{ltr},size:12pt)
      set par(first-line-indent:0pt,leading:single,spacing:single,justify:false)
      align(center,{
        sized(if other{get("title_other")}else{meta.title},if local{18pt}else{16pt})
        v(lead)
        if named{
          strong(if local{[إعداد]}else{[By]})
          linebreak()
          strong(if other{if has(private("candidate_other")){private("candidate_other")}else{candidate}}else{candidate})
          v(lead)
          strong(if local{[المشرف]}else{[Supervisor]})
          linebreak()
          strong(if other{private("supervisor_other")}else{private("supervisor")})
          if not other and has(private("supervisor_details")){linebreak();private("supervisor_details")}
          if other and has(private("co_other")){linebreak();private("co_other")}
          if not other and has(private("co_supervisor")){linebreak();private("co_supervisor");if has(private("co_details")){linebreak();private("co_details")}}
        }
        v(pitch)
        strong(text(size:14pt,if local{[الملخص]}else{[Abstract]}))
      })
      set par(first-line-indent:0pt,leading:lead,spacing:lead,justify:true)
      a
      if not other and meta.keywords_list.len()>0{
        v(lead)
        [#strong(if local{[الكلمات المفتاحية:]}else{[Keywords:]}) #meta.keywords_list.join(if local{"، "}else{", "})]
      }
    }
  }
  summary()
  summary(other:true)
  if named{
    pagebreak()
    set page(numbering:none,footer:none,header:none)
    box(width:0pt,height:0pt)
  }
}
