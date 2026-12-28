#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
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
  let degree=if doctor{"LUẬN ÁN TIẾN SĨ KINH TẾ"}else if project{"ĐỀ ÁN TỐT NGHIỆP THẠC SĨ"}else{"LUẬN VĂN THẠC SĨ KINH TẾ"}
  let body-size=if get("body_size")=="14"{14pt}else{13.5pt}
  let lead=if body-size==14pt{10.2pt}else{9.8pt}
  let single=2pt
  let fresh()=pagebreak(weak:true)
  let as-text(c)=if c.has("text"){c.text}else if c.has("children"){c.children.map(as-text).join()}else{""}
  let intro(h)=upper(as-text(h)) in ("MỞ ĐẦU","PHẦN MỞ ĐẦU","LỜI MỞ ĐẦU","INTRODUCTION")
  let ending(h)=upper(as-text(h)) in ("KẾT LUẬN","KẾT LUẬN VÀ KIẾN NGHỊ","KẾT LUẬN CHUNG","CONCLUSION","CONCLUSIONS")
  set document(title:meta.title,author:if named{meta.authors.map(a=>a.name)}else{()})
  set text(font:latin-serif,lang:"vi",region:"VN",size:body-size,top-edge:1em,bottom-edge:0pt,fill:black)
  set par(justify:true,leading:lead,spacing:lead,first-line-indent:1cm)
  set page(paper:"a4",margin:(left:3.5cm,right:2cm,top:3.5cm,bottom:3cm),numbering:none)
  show link:set text(fill:black)
  let centerline(c,size:14pt,bold:true,lines:4pt)=block(width:100%,above:0pt,below:0pt,{
    set par(first-line-indent:0pt,justify:false,leading:lines,spacing:lines)
    align(center,text(size:size,weight:if bold{"bold"}else{"regular"},c))
  })
  let cover(inner:false)={
    set page(margin:(left:4.3cm,right:3.3cm,top:3.2cm,bottom:3.3cm),
      background:place(top+left,dx:3.2cm,dy:2.2cm,rect(width:15.6cm,height:25.2cm,stroke:1.7pt,
        inset:2pt,rect(width:15.4cm,height:25cm,stroke:.6pt))))
    grid(columns:(1fr,auto),column-gutter:10pt,align:left+top,
      text(size:13pt,weight:"bold")[BỘ GIÁO DỤC VÀ ĐÀO TẠO],
      text(size:13pt,weight:"bold")[BỘ TÀI CHÍNH])
    v(8pt)
    centerline([HỌC VIỆN TÀI CHÍNH],size:13pt)
    v(if inner{1.65fr}else{2.3fr})
    centerline(upper(student),size:13pt)
    v(if inner{.7fr}else{1.3fr})
    centerline(upper(meta.title),size:13pt,lines:9.4pt)
    if inner{
      v(.6fr)
      centerline([Ngành: #get("major")],size:13pt)
      centerline([Mã số: #get("major_code")],size:13pt)
    }
    v(if inner{.6fr}else{1.5fr})
    centerline(degree,size:13pt)
    if inner{
      v(.7fr)
      align(right,block(width:70%,{
        centerline([Người hướng dẫn khoa học:],size:13pt)
        for (i,supervisor) in (private("supervisor"),private("supervisor2")).filter(x=>x!="").enumerate(){
          centerline(if private("supervisor2")!=""{[#(i+1). #supervisor]}else{supervisor},size:13pt)
        }
      }))
    }
    v(if inner{1.5fr}else{3fr})
    centerline([HÀ NỘI - #get("year")],size:13pt)
  }
  cover()
  fresh()
  cover(inner:true)
  fresh()
  let heading-title(t,outlined:true)={
    set heading(numbering:none)
    show heading:set block(above:0pt,below:lead,sticky:true)
    show heading:set text(size:body-size,weight:"bold",top-edge:1em,bottom-edge:0pt)
    show heading:set par(first-line-indent:0pt,justify:false,leading:lead)
    align(center,heading(level:1,outlined:outlined,t))
  }
  let signer(label,person)=align(right,block(width:55%,{
    centerline([Hà Nội, #get("declaration_date")],size:13pt,bold:false)
    centerline(label,size:13pt,bold:true)
    centerline([(ký ghi rõ họ tên)],size:13pt,bold:false)
    v(2.3cm)
    centerline(person,size:13pt)
  }))
  counter(page).update(1)
  set page(numbering:none,number-align:center+bottom,header-ascent:30%)
  if named and has("declaration"){
    heading-title([LỜI CAM ĐOAN],outlined:true)
    s("declaration")
    v(lead)
    signer(if doctor{[TÁC GIẢ LUẬN ÁN]}else if project{[TÁC GIẢ ĐỀ ÁN]}else{[TÁC GIẢ LUẬN VĂN]},student)
    fresh()
  }
  if named and has("acknowledgements"){
    heading-title([LỜI CẢM ƠN],outlined:true)
    s("acknowledgements")
    v(lead)
    align(right,block(width:55%,{
      centerline([Hà Nội, #get("declaration_date")],size:13pt,bold:false)
      centerline([Tác giả],size:13pt,bold:false)
      v(2.3cm)
      centerline(student,size:13pt)
    }))
    fresh()
  }
  heading-title([MỤC LỤC])
  context{
    let front-names=("LỜI CAM ĐOAN","LỜI CẢM ƠN","MỤC LỤC","DANH MỤC CÁC CHỮ VIẾT TẮT","DANH MỤC CÁC BẢNG","DANH MỤC CÁC SƠ ĐỒ, ĐỒ THỊ","DANH MỤC CÁC BIỂU ĐỒ")
    let rows=query(heading.where(outlined:true)).filter(h=>h.level<=3).map(h=>{
      let loc=h.location()
      let t=as-text(h.body)
      let ns=counter(heading).at(loc)
      let appendix=h.numbering=="1.1" and h.level==1
      let numbered=h.numbering!=none and not intro(h.body) and not ending(h.body)
      let prefix=if h.level>1 and numbered{if ns.first()==0{numbering("1.1.",..ns.slice(1))}else{numbering("1.1.",..ns)}}else{[]}
      let title=if appendix{[Phụ lục #ns.first(): #h.body]}else if h.level==1 and numbered{[#(if project{"Phần"}else{"Chương"}) #ns.first(): #upper(t)]}else if h.level==2 and numbered{upper(t)}else{h.body}
      let page=if upper(t) in front-names{[]}else{str(counter(page).at(loc).first())}
      (link(loc,prefix),link(loc,if h.level==1{strong(title)}else{title}),link(loc,page))
    }).flatten()
    set text(size:13pt)
    set par(justify:false,first-line-indent:0pt,leading:4pt,spacing:4pt)
    table(columns:(25mm,1fr,19mm),stroke:.5pt,inset:4pt,align:(left+top,left+top,center+top),
      table.header([*MỤC*],[*NỘI DUNG*],[*TRANG*]),
      [],[Trang phụ bìa],[],
      ..rows)
  }
  let abbrev()={
    if has("abbreviations") or has("symbols"){
      fresh()
      heading-title([DANH MỤC CÁC CHỮ VIẾT TẮT],outlined:true)
      s("abbreviations")
      if has("abbreviations") and has("symbols"){parbreak()}
      s("symbols")
    }
  }
  let list-floats(kind,title)=context{
    let figures=query(figure.where(kind:kind,outlined:true))
    if figures.len()>0{
      fresh()
      heading-title(title)
      set text(size:13pt)
      set par(first-line-indent:0pt,leading:4pt,spacing:4pt,justify:false)
      let aps=query(heading.where(level:1)).filter(h=>as-text(h.body)=="PHỤ LỤC")
      let rows=figures.map(f=>{
        let loc=f.location()
        let chapter=counter(heading).at(loc).first()
        let n=counter(figure.where(kind:kind)).at(loc).first()
        let app=aps.len()>0 and loc.page()>=aps.first().location().page()
        let num=if app{[PL#chapter.#n]}else{[#chapter.#n]}
        let page=str(counter(page).at(loc).first())
        (link(loc,strong(num)),link(loc,f.caption.body),link(loc,page))
      }).flatten()
      table(columns:(35mm,1fr,19mm),inset:4pt,stroke:.5pt,align:(center+top,left+top,center+top),
        table.header(
          strong(if kind==table{[Số hiệu bảng]}else{[Số hiệu sơ đồ, đồ thị]}),
          strong(if kind==table{[Tên bảng]}else{[Tên sơ đồ, đồ thị]}),
          [*Trang*]),
        ..rows)
    }
  }
  abbrev()
  list-floats(table,[DANH MỤC CÁC BẢNG])
  if has("charts"){
    fresh()
    heading-title([DANH MỤC BIỂU ĐỒ],outlined:true)
    s("charts")
  }
  list-floats(image,[DANH MỤC CÁC SƠ ĐỒ, ĐỒ THỊ])
  if has("diagrams"){
    fresh()
    heading-title([DANH MỤC SƠ ĐỒ],outlined:true)
    s("diagrams")
  }
  fresh()
  counter(page).update(1)
  set page(numbering:"1",number-align:center+bottom,header-ascent:30%)
  counter(heading).update(0)
  set heading(numbering:(..ns)=>{
    let a=ns.pos()
    if a.len()==1{[#(if project{"Phần"}else{"Chương"}) #a.first()]}
    else if a.first()==0{numbering("1.1.",..a.slice(1))}
    else{numbering("1.1.",..a)}
  })
  let chnum(n)=[#counter(heading).get().first().#n]
  set figure(numbering:chnum,gap:lead)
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
  show table.cell:set text(size:body-size)
  show table.cell:set par(first-line-indent:0pt,leading:single,spacing:single,justify:false)
  set math.equation(numbering:n=>[(#counter(heading).get().first().#n)],supplement:[Phương trình])
  show quote.where(block:true):set block(inset:(left:2cm))
  show footnote.entry:set text(size:11pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:single,spacing:single)
  {
    show heading.where(level:1):h=>{
      fresh()
      if intro(h.body){counter(heading).update(0)}
      counter(figure.where(kind:table)).update(0)
      counter(figure.where(kind:image)).update(0)
      counter(math.equation).update(0)
      block(width:100%,above:0pt,below:lead,sticky:true,
        centerline(if intro(h.body) or ending(h.body){upper(as-text(h.body))}else if project{[PHẦN #counter(heading).at(h.location()).first(): #upper(as-text(h.body))]}else{[#numbering(h.numbering,..counter(heading).at(h.location()))#linebreak()#upper(as-text(h.body))]},size:body-size,lines:lead))
      if intro(h.body){
        // Official structure does not add an abstract page; preserve any filled synopsis in the introduction.
        set text(size:body-size,weight:"regular")
        if has("abstract"){s("abstract");parbreak()}
        if has("abstract-en"){{set text(lang:"en");s("abstract-en")};parbreak()}
        if meta.keywords_list.len()>0{[#strong[Từ khóa:] #meta.keywords_list.join(", ")];parbreak()}
        if meta.keywords_en_list.len()>0{[#strong[Keywords:] #meta.keywords_en_list.join(", ")];parbreak()}
      }
    }
    show heading.where(level:2):h=>block(width:100%,above:lead,below:lead,sticky:true,{
      set text(size:body-size,weight:"bold")
      set par(first-line-indent:0pt,justify:false,leading:lead)
      [#numbering(h.numbering,..counter(heading).at(h.location())) #upper(as-text(h.body))]
    })
    show heading.where(level:3):h=>block(width:100%,above:lead,below:lead,sticky:true,{
      set text(size:body-size,weight:"bold")
      set par(first-line-indent:0pt,justify:false,leading:lead)
      [#numbering(h.numbering,..counter(heading).at(h.location())) #h.body]
    })
    show heading.where(level:4):h=>block(width:100%,above:lead,below:lead,sticky:true,{
      set text(size:body-size,weight:"bold",style:"italic")
      set par(first-line-indent:0pt,justify:false,leading:lead)
      [#numbering(h.numbering,..counter(heading).at(h.location())) #h.body]
    })
    context if (has("abstract") or has("abstract-en") or meta.keywords_list.len()>0 or meta.keywords_en_list.len()>0) and not query(heading.where(level:1)).any(h=>intro(h.body)){
      if has("abstract"){s("abstract");parbreak()}
      if has("abstract-en"){{set text(lang:"en");s("abstract-en")};parbreak()}
      if meta.keywords_list.len()>0{[#strong[Từ khóa:] #meta.keywords_list.join(", ")];parbreak()}
      if meta.keywords_en_list.len()>0{[#strong[Keywords:] #meta.keywords_en_list.join(", ")];parbreak()}
    }
    s("body")
  }
  if named and has("publications"){
    fresh()
    heading-title(if doctor{[DANH MỤC CÁC CÔNG TRÌNH ĐÃ CÔNG BỐ KẾT QUẢ NGHIÊN CỨU CỦA ĐỀ TÀI LUẬN ÁN]}else{[DANH MỤC CÔNG TRÌNH CỦA TÁC GIẢ]},outlined:true)
    s("publications")
  }
  if has("bibliography"){
    fresh()
    heading-title([DANH MỤC TÀI LIỆU THAM KHẢO])
    render-bib(s("bibliography"),size:body-size,leading:lead,entry-spacing:lead,hanging-indent:1cm)
  }
  if has("appendix"){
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
    s("appendix")
  }
  if named{
    let section(k,t)={
      if has(k){
        fresh()
        heading-title(t)
        s(k)
      }
    }
    if not doctor and has("advisor_review"){
      fresh()
      centerline([CỘNG HÒA XÃ HỘI CHỦ NGHĨA VIỆT NAM],size:13pt)
      centerline([Độc lập - Tự do - Hạnh phúc],size:13pt)
      v(lead)
      heading-title([NHẬN XÉT CỦA NGƯỜI HƯỚNG DẪN KHOA HỌC])
      set par(first-line-indent:0pt)
      [Tôi là: #private("supervisor")]
      parbreak()
      [Người hướng dẫn khoa học cho học viên: #student]
      parbreak()
      [Về đề tài: #meta.title]
      parbreak()
      [Ngành đào tạo: #get("major") #h(10pt) Mã số: #get("major_code")]
      parbreak()
      s("advisor_review")
      v(lead)
      signer([NGƯỜI NHẬN XÉT],private("supervisor"))
    }
    if not project and has("integrity_report"){
      block(width:100%,above:6pt,below:6pt,[Mục liêm chính học thuật này được xuất trong định dạng đề án tốt nghiệp thạc sĩ. Chọn loại đề án khi phù hợp.])
    }
    if project{
      section("institution_confirmation",[Ý KIẾN CỦA CƠ QUAN, ĐƠN VỊ VỀ ĐỀ ÁN TỐT NGHIỆP])
      section("integrity_report",[LIÊM CHÍNH HỌC THUẬT])
    }
    section("committee_decision",[QUYẾT ĐỊNH THÀNH LẬP HỘI ĐỒNG])
    section("committee_resolution",[QUYẾT NGHỊ CỦA HỘI ĐỒNG])
    if doctor{
      section("committee_minutes",[BIÊN BẢN HỘI ĐỒNG ĐÁNH GIÁ LUẬN ÁN])
      section("committee_signatures",[DANH SÁCH THÀNH VIÊN HỘI ĐỒNG])
      section("committee_reviews",[BẢN NHẬN XÉT LUẬN ÁN CỦA THÀNH VIÊN HỘI ĐỒNG])
    }else{
      section("reviewer1",[NHẬN XÉT CỦA PHẢN BIỆN 1])
      section("reviewer2",[NHẬN XÉT CỦA PHẢN BIỆN 2])
    }
    section("revision_confirmation",[BẢN XÁC NHẬN CHỈNH SỬA, BỔ SUNG])
  }
}
