#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib, oni-bib-default
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let s(k)=slots.at(k,default:none)
  let has(k)=s(k) not in (none,[])
  let get(k)=if meta.at(k,default:none)==none{""}else{str(meta.at(k))}
  let named=not meta.is_blind
  let private(k)=if named{get(k)}else{""}
  let doctor=get("degree_type")=="doctor"
  let project=get("degree_type")=="project"
  let student=if named{meta.authors.map(a=>a.name).join(", ")}else{""}
  let degree=if doctor{[LUẬN ÁN TIẾN SĨ]}else if project{[ĐỀ ÁN THẠC SĨ]}else{[LUẬN VĂN THẠC SĨ]}
  let body-size=13pt
  let ratio=1.3
  let lead=body-size*(ratio*1.1487179 - 1.0)
  let para-extra=4pt
  let single=2pt
  let fresh()=pagebreak(weak:true)
  let as-text(c)=if c.has("text"){c.text}else if c.has("children"){c.children.map(as-text).join()}else{""}
  let intro(h)=upper(as-text(h)) in ("ĐẶT VẤN ĐỀ","MỞ ĐẦU","PHẦN MỞ ĐẦU","LỜI MỞ ĐẦU","INTRODUCTION")
  let ending(h)=upper(as-text(h)) in ("KẾT LUẬN","KẾT LUẬN VÀ KIẾN NGHỊ","KẾT LUẬN VÀ KHUYẾN NGHỊ","KẾT LUẬN CHUNG","KIẾN NGHỊ","KHUYẾN NGHỊ","CONCLUSION","CONCLUSIONS")
  set document(title:meta.title,author:if named{meta.authors.map(a=>a.name)}else{()})
  set text(font:latin-serif,lang:"vi",region:"VN",size:body-size,top-edge:1em,bottom-edge:0pt,fill:black)
  set par(justify:true,leading:lead,spacing:lead+para-extra,first-line-indent:1cm)
  set page(paper:"a4",margin:(left:3.5cm,right:2.5cm,top:3cm,bottom:3cm),numbering:none)
  show link:set text(fill:black)
  let centerline(c,size:14pt,bold:true,lines:4pt)=block(width:100%,above:0pt,below:0pt,{
    set par(first-line-indent:0pt,justify:false,leading:lines,spacing:lines)
    align(center,text(size:size,weight:if bold{"bold"}else{"regular"},c))
  })
  let cover(inner:false)={
    let wine=rgb("#7e2437")
    let blue=rgb("#143d80")
    let gold=rgb("#f1d879")
    let bg=if not doctor and get("cover_color")=="blue"{blue}else{wine}
    set page(margin:(left:2.6cm,right:2.6cm,top:2.6cm,bottom:2.6cm),numbering:none,
      fill:if inner{white}else{bg},
      background:if inner{place(top+left,dx:1.8cm,dy:1.9cm,rect(width:17.4cm,height:25.9cm,stroke:0.7pt))}else{none})
    if not inner{
      set text(font:latin-sans,fill:gold)
      centerline([HỌC VIỆN NÔNG NGHIỆP VIỆT NAM],size:15pt)
      v(3mm)
      align(center,line(length:45%,stroke:.5pt+gold))
      v(.6fr)
      // University logo is user-supplied only; no institutional mark is distributed.
      if has("logo"){
        align(center,block(width:37mm,height:37mm,align(center+horizon,{
          show image:set image(width:37mm,height:37mm,fit:"contain",alt:"Vietnam National University of Agriculture")
          set figure(numbering:none,outlined:false)
          show figure:f=>f.body
          s("logo")
        })))
      }else{v(37mm)}
      v(.4fr)
      centerline(upper(student),size:14pt)
      v(.7fr)
      centerline(upper(meta.title),size:16pt,bold:false,lines:5pt)
      v(2.6fr)
      centerline(text(font:latin-serif,degree),size:36pt,lines:5pt)
      v(.8fr)
      centerline([HÀ NỘI - #get("year")],size:14pt,bold:false)
    }else{
      set text(font:latin-serif,fill:black)
      centerline([HỌC VIỆN NÔNG NGHIỆP VIỆT NAM],size:16pt,bold:false)
      align(center,line(length:42%,stroke:.5pt))
      v(1.4fr)
      centerline(upper(student),size:14pt,bold:false)
      v(1.5fr)
      centerline(upper(meta.title),size:18pt,lines:5pt)
      v(1.6fr)
      align(center,block(width:86%,{
        set text(size:14pt,weight:"bold")
        set par(first-line-indent:0pt,justify:false,leading:4pt,spacing:4pt)
        grid(columns:(auto,auto,1fr),align:left+top,column-gutter:4pt,row-gutter:5pt,
          if doctor{[Chuyên ngành]}else{[Ngành]},[:],get("major"),
          [Mã số],[:],get("major_code"),
          [Người hướng dẫn khoa học],[:],private("supervisor"),
          [],[],private("supervisor2"))
      }))
      v(2fr)
      centerline([HÀ NỘI - #get("year")],size:12pt)
    }
  }
  cover()
  fresh()
  cover(inner:true)
  fresh()
  let heading-title(t,outlined:true)={
    set heading(numbering:none)
    show heading:set block(above:0pt,below:lead,sticky:true)
    show heading:set text(size:14pt,weight:"bold",top-edge:1em,bottom-edge:0pt)
    show heading:set par(first-line-indent:0pt,justify:false,leading:lead)
    align(center,heading(level:1,outlined:outlined,t))
  }
  let signer(label,person)=align(right,block(width:55%,{
    if get("declaration_date")!=""{centerline([Hà Nội, #get("declaration_date")],size:13pt,bold:false)}
    centerline(label,size:13pt,bold:false)
    v(2.3cm)
    centerline(person,size:13pt)
  }))
  counter(page).update(1)
  set page(numbering:"i",number-align:center+bottom,footer-descent:30%)
  if named and has("declaration"){
    heading-title([LỜI CAM ĐOAN],outlined:true)
    s("declaration")
    v(lead)
    signer(if doctor{[Tác giả luận án]}else{[Tác giả luận văn]},student)
    fresh()
  }
  if named and has("acknowledgements"){
    heading-title([LỜI CẢM ƠN],outlined:true)
    s("acknowledgements")
    v(lead)
    signer(if doctor{[Tác giả luận án]}else{[Học viên]},student)
    fresh()
  }
  let abbrev()={
    if has("abbreviations") or has("symbols"){
      heading-title([DANH MỤC CHỮ VIẾT TẮT],outlined:true)
      s("abbreviations")
      if has("abbreviations") and has("symbols"){parbreak()}
      s("symbols")
      fresh()
    }
  }

  heading-title([MỤC LỤC],outlined:true)
  {
    set text(size:12pt)
    let list-lead=if doctor{12pt*(1.5*1.1487179 - 1)}else{12pt*(1.3*1.1487179 - 1)}
    set par(first-line-indent:0pt,leading:list-lead,spacing:list-lead,justify:false)
    show outline.entry:e=>link(e.element.location(),block(width:100%,above:0pt,below:list-lead,inset:(left:(e.level - 1)*4mm),{
      let el=e.element
      let label=as-text(el.body)
      let ap=el.numbering=="1.1" and e.level==1
      set text(weight:if e.level==1{"bold"}else{"regular"})
      if ap{[Phụ lục #counter(heading).at(el.location()).first().];h(4pt)}
      else if el.numbering!=none{
        e.prefix()
        h(4pt)
      }
      el.body
      box(width:1fr,repeat[.]);e.page()
    }))
    align(right,emph[Trang])
    outline(title:none,depth:3)
  }
  fresh()
  abbrev()
  let list-floats(kind,title)=context{
    let entries=query(figure.where(kind:kind,outlined:true))
    if entries.len()>0{
      heading-title(title,outlined:true)
      set text(size:12pt)
      let list-lead=if doctor{12pt*(1.5*1.1487179 - 1)}else{12pt*(1.3*1.1487179 - 1)}
      set par(first-line-indent:0pt,leading:list-lead,spacing:list-lead,justify:false)
      let aps=query(heading.where(level:1)).filter(h=>as-text(h.body)=="PHỤ LỤC")
      let number-at(e)={
        let loc=e.location()
        let chapter=counter(heading).at(loc).first()
        let n=counter(figure.where(kind:kind)).at(loc).first()
        let app=aps.len()>0 and loc.page()>=aps.first().location().page()
        if app{[PL#chapter.#n]}else{[#chapter.#n]}
      }
      if doctor{
        let rows=()
        for e in entries{
          let loc=e.location()
          rows+=(
            link(loc,number-at(e)),
            link(loc,e.caption.body),
            link(loc,str(counter(page).at(loc).first())),
          )
        }
        grid(columns:(auto,1fr,auto),column-gutter:8pt,row-gutter:6pt,
          align:(left+top,left+top,right+top),
          [*TT*],if kind==table{[*Tên bảng*]}else{[*Tên hình*]},[*Trang*],
          ..rows)
      }else{
        for e in entries{
          let loc=e.location()
          link(loc,block(width:100%,above:0pt,below:lead,{
            [#(if kind==table{[Bảng]}else{[Hình]}) #number-at(e). #e.caption.body]
            box(width:1fr,repeat[.])
            str(counter(page).at(loc).first())
          }))
        }
      }
      fresh()
    }
  }
  list-floats(table,[DANH MỤC BẢNG])
  list-floats(image,[DANH MỤC ĐỒ THỊ, HÌNH, SƠ ĐỒ])
  if has("abstract") or meta.keywords_list.len()>0{
    heading-title(if doctor{[TRÍCH YẾU LUẬN ÁN]}else{[TRÍCH YẾU LUẬN VĂN]},outlined:true)
    {
      set par(first-line-indent:0pt,spacing:4pt)
      [#strong[Tên tác giả:] #student]
      parbreak()
      [#strong[ #(if doctor{"Tên luận án"}else{"Tên luận văn"}):] #meta.title]
      parbreak()
      grid(columns:(1fr,1fr),align:left+top,
        [#strong[Chuyên ngành:] #get("major")],[#strong[Mã số:] #get("major_code")])
      parbreak()
      [#strong[Tên cơ sở đào tạo:] Học viện Nông nghiệp Việt Nam]
    }
    s("abstract")
    if meta.keywords_list.len()>0{parbreak();[#strong[Từ khóa:] #meta.keywords_list.join(", ")]}
    fresh()
  }
  if has("abstract-en") or meta.keywords_en_list.len()>0{
    heading-title([THESIS ABSTRACT],outlined:true)
    {
      set text(lang:"en")
      set par(first-line-indent:0pt,spacing:4pt)
      [#strong[ #(if doctor{"PhD candidate"}else{"Author"}):] #(if private("student_en")==""{student}else{private("student_en")})]
      parbreak()
      [#strong[Thesis title:] #get("title_en")]
      parbreak()
      grid(columns:(1fr,1fr),align:left+top,
        [#strong[Major:] #get("major_en")],[#strong[Code:] #get("major_code")])
      parbreak()
      [#strong[Educational organization:] Vietnam National University of Agriculture (VNUA)]
    }
    {
      set text(lang:"en")
      s("abstract-en")
      if meta.keywords_en_list.len()>0{parbreak();[#strong[Keywords:] #meta.keywords_en_list.join(", ")]}
    }
    fresh()
  }
  counter(page).update(1)
  set page(numbering:"1",number-align:center+bottom,footer-descent:30%)
  counter(heading).update(0)
  set heading(numbering:(..ns)=>{
    let a=ns.pos()
    if a.len()==1{[Phần #a.first().]}
    else{numbering("1.1.",..a)}
  })
  let chnum(n)=[#counter(heading).get().first().#n]
  set figure(numbering:chnum,gap:6pt)
  show figure.where(kind:table):set figure(supplement:[Bảng])
  show figure.where(kind:image):set figure(supplement:[Hình])
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.caption:c=>block(width:100%,above:lead,below:lead,sticky:c.kind==table,{
    set par(first-line-indent:0pt,justify:false,leading:lead,spacing:lead)
    align(center,text(size:body-size,weight:"bold",style:"normal",
      [#c.supplement #c.counter.display(c.numbering). #c.body]))
  })
  set table(align:left+top,stroke:.5pt,inset:4pt)
  show table.cell:set text(size:12pt)
  show table.cell:set par(first-line-indent:0pt,leading:12pt*(1.3*1.1487179 - 1),spacing:0pt,justify:false)
  set math.equation(numbering:n=>[(#counter(heading).get().first().#n)],supplement:[Công thức])
  show quote.where(block:true):set block(inset:(left:2cm))
  show footnote.entry:set text(size:11pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:single,spacing:single)
  {
    show heading.where(level:1):h=>{
      fresh()
      counter(figure.where(kind:table)).update(0)
      counter(figure.where(kind:image)).update(0)
      counter(math.equation).update(0)
      block(width:100%,above:18pt,below:lead+16pt,sticky:true,{
        centerline([PHẦN #counter(heading).at(h.location()).first().],size:14pt,lines:lead)
        v(lead)
        centerline(upper(as-text(h.body)),size:14pt,lines:lead)
      })
    }
    show heading.where(level:2):h=>block(width:100%,above:lead+6pt,below:lead+6pt,sticky:true,{
      set text(size:body-size,weight:"bold")
      set par(first-line-indent:0pt,justify:false,leading:lead)
      [#numbering(h.numbering,..counter(heading).at(h.location())) #upper(as-text(h.body))]
    })
    show heading.where(level:3):h=>block(width:100%,above:lead+4pt,below:lead+4pt,sticky:true,{
      set text(size:body-size,weight:"bold",style:"normal")
      set par(first-line-indent:0pt,justify:false,leading:lead)
      [#numbering(h.numbering,..counter(heading).at(h.location())) #h.body]
    })
    show heading.where(level:4):h=>block(width:100%,above:lead+4pt,below:lead+4pt,sticky:true,{
      set text(size:body-size,weight:"bold",style:"italic")
      set par(first-line-indent:0pt,justify:false,leading:lead)
      [#numbering(h.numbering,..counter(heading).at(h.location())) #h.body]
    })
    s("body")
  }
  let works()={
    if named and has("publications"){
      fresh()
      heading-title([DANH MỤC CÁC CÔNG TRÌNH CÔNG BỐ],outlined:true)
      s("publications")
    }
  }
  let reference-list()=if has("bibliography") or has("bib_manual"){
    fresh()
    heading-title([TÀI LIỆU THAM KHẢO],outlined:true)
    set text(size:12pt)
    let ref-lead=12pt*((if doctor{1.5}else{1.3})*1.1487179 - 1)
    set par(first-line-indent:0pt,leading:ref-lead,spacing:ref-lead)
    if doctor and slots.at("bib_entries",default:()).len()>0{
      if has("bib_manual"){s("bib_manual");parbreak()}
      let numbered=()
      for (i,e) in slots.bib_entries.enumerate(){
        numbered.push(e + (label:[#(i+1).]))
      }
      oni-bib-default(mode:"grid",entries:numbered,leading:ref-lead,entry-spacing:ref-lead)
    }else if has("bibliography"){render-bib(s("bibliography"),size:12pt,leading:ref-lead,entry-spacing:ref-lead,hanging-indent:if doctor{0.63cm}else{1cm})}
    else if has("bib_manual"){s("bib_manual")}
  }
  let appendices()=if has("appendix"){
    fresh()
    set page(numbering:"1",number-align:center+bottom)
    heading-title([PHỤ LỤC],outlined:true)
    counter(heading).update(0)
    set heading(numbering:"1.1",outlined:true)
    let apnum(n)=[PL#counter(heading).get().first().#n]
    set figure(numbering:apnum)
    set math.equation(numbering:n=>[(PL#counter(heading).get().first().#n)])
    show heading.where(level:1):head=>{
      let n=counter(heading).at(head.location()).first()
      if n>1{fresh()}
      counter(figure.where(kind:table)).update(0)
      counter(figure.where(kind:image)).update(0)
      counter(math.equation).update(0)
      block(width:100%,above:0pt,below:lead,sticky:true,centerline([PHỤ LỤC #n. #upper(as-text(head.body))],size:body-size))
    }
    set text(size:12pt)
    s("appendix")
  }
  works()
  reference-list()
  appendices()
}
