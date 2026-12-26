#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  // Same-language abstract aliases share one section; keep both distinct texts.
  let same-abstract-key = if meta.at("degree_type",default:"")=="doctor" or meta.at("lang_code",default:"vi")=="en" { "abstract-en" } else { "abstract-vi" }
  if same-abstract-key != none {
    let primary-abstract = slots.at("abstract", default: none)
    let language-abstract = slots.at(same-abstract-key, default: none)
    if language-abstract not in (none, [], [ ], "") {
      slots.insert("abstract", if primary-abstract in (none, [], [ ], "") or primary-abstract == language-abstract {
        language-abstract
      } else {
        [#primary-abstract #parbreak() #language-abstract]
      })
      slots.insert(same-abstract-key, none)
    }
  }

  show: oni-academic-defaults
  let s(k)=slots.at(k,default:none)
  let has(k)=s(k) not in (none,[])
  let get(k)=if meta.at(k,default:none)==none{""}else{str(meta.at(k))}
  let named=not meta.is_blind
  let private(k)=if named{get(k)}else{""}
  let doctor=get("degree_type")=="doctor"
  let en=doctor or str(meta.lang_code)=="en"
  let tr(v,e)=if en{e}else{v}
  let student=if named{meta.authors.map(a=>a.name).join(", ")}else{""}
  let degree=if doctor{[DOCTORAL DISSERTATION OF]}else{tr([LUẬN VĂN THẠC SĨ],[MASTER THESIS OF])}
  let body-size=13pt
  let ratio=1.5
  let lead=body-size*(ratio*1.1487179 - 1.0)
  let para-extra=0pt
  let single=2pt
  let fresh()=pagebreak(weak:true)
  let as-text(c)=if c.has("text"){c.text}else if c.has("children"){c.children.map(as-text).join()}else{""}
  let intro(h)=upper(as-text(h)) in ("MỞ ĐẦU","PHẦN MỞ ĐẦU","LỜI MỞ ĐẦU","INTRODUCTION")
  let ending(h)=upper(as-text(h)) in ("KẾT LUẬN","KẾT LUẬN VÀ KIẾN NGHỊ","KẾT LUẬN VÀ KHUYẾN NGHỊ","KẾT LUẬN CHUNG","CONCLUSION","CONCLUSIONS")
  set document(title:meta.title,author:if named{meta.authors.map(a=>a.name)}else{()})
  set text(font:latin-serif,lang:if en{"en"}else{"vi"},size:body-size,top-edge:1em,bottom-edge:0pt,fill:black)
  set par(justify:true,leading:lead,spacing:lead+para-extra,first-line-indent:12.7mm)
  set page(paper:"a4",margin:(left:3.5cm,right:2cm,top:3.5cm,bottom:3cm),numbering:none)
  show link:set text(fill:black)
  let centerline(c,size:14pt,bold:true,lines:4pt)=block(width:100%,above:0pt,below:0pt,{
    set par(first-line-indent:0pt,justify:false,leading:lines,spacing:lines)
    align(center,text(size:size,weight:if bold{"bold"}else{"regular"},c))
  })
  let cover(inner:false)={
    set page(margin:(left:2.6cm,right:2.6cm,top:2.2cm,bottom:2.4cm),numbering:none)
    centerline(tr([TỔNG LIÊN ĐOÀN LAO ĐỘNG VIỆT NAM],[VIETNAM GENERAL CONFEDERATION OF LABOUR]),size:14pt,bold:false)
    centerline(tr([TRƯỜNG ĐẠI HỌC TÔN ĐỨC THẮNG],[TON DUC THANG UNIVERSITY]),size:14pt)
    centerline(upper(get("faculty")),size:14pt)
    // Add an authorized university logo using slot:logo, with meaningful alt text.
    if has("logo"){
      v(4pt)
      align(center,block(width:43mm,height:25mm,align(center+horizon,{
        show image:set image(width:43mm,height:25mm,fit:"contain",alt:"Ton Duc Thang University")
        set figure(numbering:none,outlined:false)
        show figure:f=>f.body
        s("logo")
      })))
    }else{v(25mm)}
    v(1.4fr)
    centerline(upper(student),size:14pt)
    v(1.4fr)
    centerline(upper(meta.title),size:if inner{22pt}else{24pt},lines:7pt)
    v(1.1fr)
    centerline(degree,size:if inner{20pt}else{22pt})
    centerline(upper(get("major")),size:if inner{20pt}else{22pt},lines:7pt)
    v(1.8fr)
    centerline([#tr([THÀNH PHỐ HỒ CHÍ MINH],[HO CHI MINH CITY])#if get("year")!=""{[#tr([, NĂM ],[, YEAR ])#get("year")]}],size:14pt,bold:true)
  }
  cover()
  fresh()
  cover(inner:true)
  fresh()
  let heading-title(t,outlined:true)={
    set heading(numbering:none)
    show heading:set block(above:0pt,below:lead,sticky:true)
    show heading:set text(size:16pt,weight:"bold",top-edge:1em,bottom-edge:0pt)
    show heading:set par(first-line-indent:0pt,justify:false,leading:lead)
    align(center,heading(level:1,outlined:outlined,t))
  }
  let signer(label,person)=align(right,block(width:55%,{
    if get("declaration_date")!=""{centerline([#tr([TP. Hồ Chí Minh],[Ho Chi Minh City]), #get("declaration_date")],size:13pt,bold:false)}
    centerline(label,size:13pt,bold:false)
    v(2.3cm)
    centerline(person,size:13pt)
  }))
  counter(page).update(1)
  set page(numbering:"i",number-align:center+top,header-ascent:30%)
  if named and has("acknowledgements"){
    heading-title(tr([LỜI CẢM ƠN],[ACKNOWLEDGMENT]),outlined:false)
    s("acknowledgements")
    v(lead)
    signer(tr([Tác giả],[Author]),student)
    fresh()
  }
  if named{
    set par(first-line-indent:0pt,justify:false,leading:lead)
    tr([Công trình được hoàn thành tại Trường Đại học Tôn Đức Thắng.],[This #(if doctor{[dissertation]}else{[thesis]}) was carried out at Ton Duc Thang University.])
    parbreak()
    tr([Cán bộ hướng dẫn khoa học:],[Advisor:]) 
    parbreak()
    for ad in (private("supervisor"),private("supervisor2")).filter(x=>x!=""){
      block(width:100%,above:3pt,below:3pt,align(left,[#ad #box(width:1fr,repeat[.])]))
    }
    v(lead)
    if en{
      [This #(if doctor{[dissertation]}else{[thesis]}) is defended at the #(if doctor{[Doctoral Dissertation]}else{[Master's Thesis]}) Examination Committee at Ton Duc Thang University on #get("defense_date") pursuant to Decision #get("decision_no") on #get("decision_date").]
    }else{
      [Luận văn thạc sĩ được bảo vệ tại Hội đồng đánh giá luận văn thạc sĩ Trường Đại học Tôn Đức Thắng vào #get("defense_date") theo Quyết định số #get("decision_no") ngày #get("decision_date").]
    }
    parbreak()
    tr([Thành phần Hội đồng đánh giá luận văn thạc sĩ gồm:],[Members of the Examination Committee:])
    let members=get("committee").split("\n").filter(x=>x!="")
    for (i,m) in members.enumerate(){
      let parts=m.split("|")
      grid(columns:(auto,1fr,auto),column-gutter:5pt,align:left+top,[#(i+1).],parts.first(),if parts.len()>1{parts.last()}else{[]})
    }
    v(lead)
    tr([Xác nhận của Chủ tịch Hội đồng và Trưởng khoa sau khi nhận luận văn đã sửa chữa (nếu có).],[Confirmation of the Chairman of the Examination Committee and the Dean of the faculty after receiving the modified thesis (if any).])
    v(lead)
    grid(columns:(1fr,1fr),align:center+top,column-gutter:20pt,block({
      strong(tr([CHỦ TỊCH HỘI ĐỒNG],[CHAIRMAN]))
      v(2cm)
      get("chair")
    }),block({
      strong(tr([TRƯỞNG KHOA],[DEAN OF FACULTY]))
      v(2cm)
      get("dean")
    }))
    fresh()
  }
  if named and has("declaration"){
    heading-title(tr([CÔNG TRÌNH ĐƯỢC HOÀN THÀNH TẠI TRƯỜNG ĐẠI HỌC TÔN ĐỨC THẮNG],[DECLARATION OF AUTHORSHIP]),outlined:false)
    s("declaration")
    v(lead)
    signer(tr([Tác giả],[Author]),student)
    fresh()
  }
  if has("abstract") or has("abstract-en") or has("abstract-vi"){
    let section(t,body,title,keywords,label,l)={
      if title not in ("",none,[],[ ]) { heading-title(upper(title),outlined:false) }
      heading-title(t,outlined:false)
      set text(lang:l,size:body-size)
      body
      if keywords.len()>0{parbreak();[#strong(label) #keywords.join(", ")]}
    }
    if en{
      if has("abstract") or has("abstract-en"){
        section([ABSTRACT],if has("abstract"){s("abstract")}else{s("abstract-en")},meta.title,meta.keywords_list,[Keywords:],"en")
        if has("abstract") and has("abstract-en"){s("abstract-en")}
        fresh()
      }
      if has("abstract-vi"){section([TÓM TẮT],s("abstract-vi"),get("title_vi"),(),[Từ khóa:],"vi");fresh()}
    }else{
      if has("abstract"){section([TÓM TẮT],s("abstract"),meta.title,meta.keywords_list,[Từ khóa:],"vi");fresh()}
      if has("abstract-en"){section([ABSTRACT],s("abstract-en"),get("title_en"),meta.keywords_en_list,[Keywords:],"en");fresh()}
      if has("abstract-vi"){s("abstract-vi");fresh()}
    }
  }
  let abbrev()={
    if has("abbreviations") or has("symbols"){
      heading-title(tr([DANH MỤC CÁC CHỮ VIẾT TẮT],[ABBREVIATIONS]),outlined:true)
      s("abbreviations")
      if has("abbreviations") and has("symbols"){parbreak()}
      s("symbols")
      fresh()
    }
  }

  heading-title(tr([MỤC LỤC],[CONTENTS]),outlined:false)
  {
    set par(first-line-indent:0pt,leading:lead,spacing:lead,justify:false)
    show outline.entry:e=>link(e.element.location(),block(width:100%,above:0pt,below:lead,inset:(left:(e.level - 1)*4mm),{
      let el=e.element
      let label=as-text(el.body)
      let ap=el.numbering=="1.1" and e.level==1
      set text(weight:if e.level==1{"bold"}else{"regular"})
      if ap{[#tr([Phụ lục],[Appendix]) #counter(heading).at(el.location()).first().];h(4pt)}
      else if el.numbering!=none and true{
        e.prefix()
        h(4pt)
      }
      if e.level==1 and not ap and el.numbering!=none{upper(label)}else{el.body}
      if label!="Trang phụ bìa"{box(width:1fr,repeat[.]);e.page()}
    }))
    
    outline(title:none,depth:3)
  }
  fresh()
  let list-floats(kind,title)=context{
    let entries=query(figure.where(kind:kind,outlined:true))
    if entries.len()>0{
      heading-title(title,outlined:true)
      set text(size:body-size)
      set par(first-line-indent:0pt,leading:lead,spacing:lead,justify:false)
      let aps=query(heading.where(level:1)).filter(h=>as-text(h.body) in ("PHỤ LỤC","APPENDIX"))
      for e in entries{
        let loc=e.location()
        let chapter=counter(heading).at(loc).first()
        let n=counter(figure.where(kind:kind)).at(loc).first()
        let app=aps.len()>0 and loc.page()>=aps.first().location().page()
        let num=if app{[#tr([PL],[A])#chapter.#n]}else{[#chapter.#n]}
        link(loc,block(width:100%,above:0pt,below:lead,{
          [#(if kind==table{tr([Bảng],[Table])}else{tr([Hình],[Figure])}) #num. #e.caption.body]
          box(width:1fr,repeat[.])
          str(counter(page).at(loc).first())
        }))
      }
      fresh()
    }
  }
  list-floats(image,tr([DANH MỤC HÌNH VẼ],[LIST OF FIGURES]))
  list-floats(table,tr([DANH MỤC BẢNG BIỂU],[LIST OF TABLES]))
  abbrev()
  counter(page).update(1)
  set page(numbering:"1",number-align:center+top,header-ascent:30%)
  counter(heading).update(0)
  set heading(numbering:(..ns)=>{
    let a=ns.pos()
    if a.len()==1{[#tr([CHƯƠNG],[CHAPTER]) #a.first().]}
    else if a.first()==0{numbering("1.1.",..a.slice(1))}
    else{numbering("1.1.",..a)}
  })
  let chnum(n)=[#counter(heading).get().first().#n]
  set figure(numbering:chnum,gap:lead)
  show figure.where(kind:table):set figure(supplement:tr([Bảng],[Table]))
  show figure.where(kind:image):set figure(supplement:tr([Hình],[Figure]))
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.caption:c=>block(width:100%,above:lead,below:lead,sticky:c.kind==table,{
    set par(first-line-indent:0pt,justify:false,leading:lead,spacing:lead)
    align(center,text(size:body-size,weight:"regular",style:"normal",
      [#c.supplement #c.counter.display(c.numbering): #c.body]))
  })
  set table(align:left+top,stroke:.5pt,inset:4pt)
  show table.cell:set text(size:body-size)
  show table.cell:set par(first-line-indent:0pt,leading:single,spacing:single,justify:false)
  set math.equation(numbering:n=>[(#counter(heading).get().first().#n)],supplement:tr([Công thức],[Equation]))
  show footnote.entry:set text(size:11pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:single,spacing:single)
  {
    show heading.where(level:1):h=>{
      fresh()
      
      counter(figure.where(kind:table)).update(0)
      counter(figure.where(kind:image)).update(0)
      counter(math.equation).update(0)
      block(width:100%,above:0pt,below:lead,sticky:true,
        centerline([#tr([CHƯƠNG],[CHAPTER]) #counter(heading).at(h.location()).first(). #upper(as-text(h.body))],size:13pt,lines:lead))
    }
    show heading.where(level:2):h=>block(width:100%,above:lead,below:lead,sticky:true,{
      set text(size:body-size,weight:"bold")
      set par(first-line-indent:0pt,justify:false,leading:lead)
      [#numbering(h.numbering,..counter(heading).at(h.location())) #h.body]
    })
    show heading.where(level:3):h=>block(width:100%,above:lead,below:lead,sticky:true,{
      set text(size:body-size,weight:"bold",style:"italic")
      set par(first-line-indent:0pt,justify:false,leading:lead)
      [#numbering(h.numbering,..counter(heading).at(h.location())) #h.body]
    })
    show heading.where(level:4):h=>block(width:100%,above:lead,below:lead,sticky:true,{
      set text(size:body-size,weight:"regular",style:"italic")
      set par(first-line-indent:0pt,justify:false,leading:lead)
      [#numbering(h.numbering,..counter(heading).at(h.location())) #h.body]
    })
    s("body")
  }
  let works()={
    if named and has("publications"){
      fresh()
      heading-title(tr([DANH MỤC CÁC CÔNG TRÌNH CÔNG BỐ CỦA TÁC GIẢ],[LIST OF PUBLISHED PAPERS BY AUTHOR]),outlined:true)
      s("publications")
    }
  }
  let reference-list()=if has("bibliography") or has("legal_references"){
    fresh()
    heading-title(tr([DANH MỤC TÀI LIỆU THAM KHẢO],[REFERENCES]),outlined:true)
    if has("legal_references"){strong(tr([A. Văn bản quy phạm pháp luật],[A. Legal documents]));parbreak();s("legal_references");parbreak();strong(tr([B. Tài liệu tham khảo],[B. References]));parbreak()}
    if has("bibliography"){render-bib(s("bibliography"),size:body-size,leading:lead,entry-spacing:lead,hanging-indent:1cm)}

  }
  let appendices()=if has("appendix"){
    fresh()
    set page(numbering:"1",number-align:center+top)
    heading-title(tr([PHỤ LỤC],[APPENDIX]),outlined:true)
    counter(heading).update(0)
    set heading(numbering:"1.1",outlined:true)
    let apnum(n)=[#tr([PL],[A])#counter(heading).get().first().#n]
    set figure(numbering:apnum)
    set math.equation(numbering:n=>[(#tr([PL],[A])#counter(heading).get().first().#n)])
    show heading.where(level:1):head=>{
      let n=counter(heading).at(head.location()).first()
      if n>1{fresh()}
      counter(figure.where(kind:table)).update(0)
      counter(figure.where(kind:image)).update(0)
      counter(math.equation).update(0)
      block(width:100%,above:0pt,below:lead,sticky:true,centerline([#tr([PHỤ LỤC],[APPENDIX]) #n. #upper(as-text(head.body))],size:body-size))
    }
    s("appendix")
  }
  works()
  reference-list()
  appendices()
}
