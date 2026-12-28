#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib, oni-bib-default
#let oni-template(meta: (:), slots: (:)) = {
  let render-appendix(doc) = {
    if doc in (none, [], [ ]) { return }
    counter(heading).update(0)
    set heading(numbering: (..args) => {
      let ns = args.pos()
      if ns.len() == 1 { "附录 " + numbering("A", ns.first()) }
      else { numbering("A.1", ..ns) }
    }, supplement: [附录])
    let part(run) = if run.len() > 0 { context {
      let letter = numbering("A", calc.max(1, counter(heading).get().first()))
      let num(n) = letter + str(n)
      show figure.where(kind: image): set figure(numbering: num)
      show figure.where(kind: table): set figure(numbering: num)
      set math.equation(numbering: n => "(" + num(n) + ")", supplement: [式])
      run.join()
    }}
    let items = if doc.func() == [].func() { doc.children } else { (doc,) }
    let run = ()
    if not items.any(it => it.func() == heading and it.depth == 1) {
      heading[ ]
      counter(figure.where(kind: image)).update(0)
      counter(figure.where(kind: table)).update(0)
      counter(math.equation).update(0)
    }
    for it in items {
      if it.func() == heading and it.depth == 1 {
        part(run)
        run = ()
        counter(figure.where(kind: image)).update(0)
        counter(figure.where(kind: table)).update(0)
        counter(math.equation).update(0)
        it
      } else { run.push(it) }
    }
    part(run)
  }
  // Preserve any note supplied in the abstract as a parenthetical note;
  // the spanning abstract cannot retain a page-bottom footnote.
  let abstract-note(c, en:false) = {
    show footnote: note => if en {[(#note.body)]} else {[（#note.body）]}
    c
  }
  let contains-note(c) = if c in (none,[],[ ],"") {false}
    else if c.func() == footnote {true}
    else if c.has("children") {c.children.any(contains-note)}
    else if c.has("body") {contains-note(c.body)}
    else {false}
  let slots = slots
  for k in ("abstract","abstract-en") {
    let c = slots.at(k,default:none)
    if contains-note(c){slots.insert(k,abstract-note(c,en:k=="abstract-en"))}
  }

  show: oni-academic-defaults
  let g(k) = meta.at(k,default:"")
  let s(k) = slots.at(k,default:[])
  let kind = meta.at("article_kind",default:"research")
  let brief = kind in ("brief","case")
  let sect = if kind=="review" {[综　述]} else if kind=="brief" {[研究简报]} else if kind=="case" {[病例报告]} else {[论　著]}
  let code = if kind=="brief" {"B"} else if kind=="case" {"D"} else {"A"}
  let size = if brief {8.8pt} else {10.3pt}
  let pitch = if brief {14.2pt} else {15.7pt}
  let lead = pitch - size
  let face = zh-serif + latin-serif
  let sans = zh-sans + latin-serif
  let w = 178mm
  let authors = if meta.is_blind {()} else {meta.authors}
  let all-units=authors.map(a=>a.affiliation_list).flatten()
  let units=all-units.map(u=>u.name).dedup()
  let en-unit(n)=all-units.find(u=>u.name==n and u.at("name_en",default:"")!="")
  let corresponding=authors.find(a=>a.at("corresponding",default:false)==true)
  let byline(english:false) = authors.filter(a=>not english or a.at("name_en",default:"")!="").map(a=>[
    #if english {a.name_en} else {a.name}
    #super([
      #if units.len()>1 {a.affiliation_list.map(u=>str(units.position(n=>n==u.name)+1)).dedup().join(",")}
      #if a.at("corresponding",default:false)==true {text("*")}
    ])
  ]).join(if english {[, ]} else {[，]})
  let unit-line(english:false)=units.enumerate().filter(((i,n))=>not english or en-unit(n)!=none).map(((i,n))=>[
    #if units.len()>1 {if english {super(str(i+1))}else{[#(i+1) ]}}#if english {en-unit(n).name_en} else {n}
  ]).join(if english {[; ]}else{[；]})
  let plain(c,fs:8.7pt,gap:4pt,where:left,font:face,weight:"regular",style:"normal")=block(width:100%,above:gap,below:gap,align(where,{
    set par(first-line-indent:0pt,leading:gap,spacing:gap,justify:where==left)
    text(size:fs,font:font,weight:weight,style:style,top-edge:fs,bottom-edge:0pt,c)
  }))
  let private-field(label,k,fs:7.8pt,font:face)=if not meta.is_blind and g(k)!="" {
    plain([#strong(label)#g(k)],fs:fs,gap:3pt,font:font)
  }
  set document(title:meta.title,author:authors.map(a=>a.name))
  let head=context {
    set text(font:face,size:7.8pt,top-edge:7.8pt,bottom-edge:0pt)
    let num=counter(page).get().first()
    grid(columns:(25pt,1fr,25pt),align:(left,center,right),
      if calc.rem(num,2)==0 {[·#(num)·]}else{[]},
      [中国寄生虫学与寄生虫病杂志　Chin J Parasitol Parasit Dis],
      if calc.rem(num,2)==1 {[·#(num)·]}else{[]}
    )
    line(length:100%,stroke:0.4pt)
  }
  let frame=(width:216mm,height:303mm,margin:(x:19mm,top:30mm,bottom:30mm),header:head,header-ascent:7mm,footer:none)
  set page(..frame,columns:2)
  set columns(gutter:6.5mm)
  set text(font:face,size:size,lang:"zh",top-edge:size,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:lead,spacing:lead,justify:true)
  set footnote.entry(separator:line(length:36mm,stroke:.45pt),clearance:8pt,gap:3pt,indent:0pt)
  show footnote.entry:set text(size:7.8pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:3pt,spacing:3pt)
  let front=block(width:100%,{
    plain([【#sect】],fs:14.5pt,where:right)
    plain(meta.title,fs:if brief{15.7pt}else{20.5pt},font:if brief{sans}else{face},weight:"bold",where:center,gap:6pt)
    if authors.len()>0 {plain(byline(),fs:10.3pt,where:center,font:zh-kai+latin-serif,gap:6pt)}
    pad(x:18pt,{
      if s("abstract")!=[] {
        plain([#strong(if kind=="research"{[【摘要】]}else{[【提要】]})　#s("abstract")],gap:5.5pt)
      }
      if meta.keywords_list.len()>0 {plain([#strong[【关键词】]　#meta.keywords_list.join("；")],gap:5.5pt)}
    })
    if g("classification")!="" {plain([#strong[中图分类号：]#g("classification")　　#strong[文献标识码：]#code],gap:5pt)}
    if g("title_en")!="" {
      plain(g("title_en"),fs:12pt,font:latin-serif,weight:"bold",where:center,gap:5pt)
      if authors.any(a=>a.at("name_en",default:"")!="") {plain(byline(english:true),fs:8.7pt,where:center,font:latin-serif)}
      if units.any(n=>en-unit(n)!=none) {plain(unit-line(english:true),fs:8.7pt,where:center,font:latin-serif,style:"italic")}
    }
    pad(x:18pt,{
      if s("abstract-en")!=[] {plain([#strong[【Abstract】]　#s("abstract-en")],font:latin-serif+zh-serif,gap:5.5pt)}
      if meta.keywords_en_list.len()>0 {plain([#strong[【Keywords】]　#meta.keywords_en_list.join("; ")],font:latin-serif+zh-serif,gap:5.5pt)}
      private-field([Supported by: ],"funding_en",font:latin-serif)
      if corresponding!=none and corresponding.at("email",default:"")!="" {
        plain([#text("*") Corresponding author, E-mail: #corresponding.email],font:latin-serif,fs:7.8pt)
      }
    })
  })
  let notes=if not meta.is_blind and (units.len()>0 or g("funding")!="" or g("author_bio")!="" or g("corresponding_bio")!=""){block(width:100%,{
    line(length:36mm,stroke:.45pt)
    private-field([基金项目：],"funding")
    if units.len()>0 {plain([#strong[作者单位：]#unit-line()],fs:7.8pt,gap:3pt)}
    private-field([作者简介：],"author_bio")
    private-field([通信作者：],"corresponding_bio")
  })}else{[]}
  context {
    if measure(front,width:w).height+measure(notes,width:w).height>570pt{
      set page(..frame,columns:1)
      front
      notes
    }else{
      place(top,scope:"parent",float:true,clearance:7pt,front)
      if notes!=[]{place(bottom,scope:"parent",float:true,clearance:7pt,notes)}
    }
  }
  let body=s("body")
  let heads=body.fields().at("children",default:(body,)).filter(x=>x.func()==heading)
  let initial=heads.first(default:none)
  let second=heads.at(1,default:none)
  let intro=initial!=none and initial.body in ([前言],[引言]) and (second==none or second.depth==1)
  set heading(numbering:(..args)=>{
    let ns=args.pos()
    if intro {ns.at(0)=ns.first()-1}
    if intro and ns.len()==1 and ns.first()==0 {[]}else if ns.len()<=3 {numbering("1.1",..ns)}else{numbering("（1）",ns.last())}
  })
  show heading: h => block(width:100%,above:lead,below:lead,sticky:true,{
    set par(first-line-indent:0pt,leading:lead)
    text(h,font:if h.level==1{sans}else if h.level==2{zh-kai+latin-serif}else{face},
      size:if h.level==1 and not brief{11.8pt}else{size},weight:if h.level==1{"bold"}else{"regular"})
  })
  set figure(gap:5pt)
  show figure.where(kind:image):set figure(supplement:[图],numbering:"1")
  show figure.where(kind:table):set figure(supplement:[表],numbering:"1")
  show figure.where(kind:table):set figure.caption(position:top)
  set figure.caption(separator:h(.55em))
  show figure.caption: c=>block(width:100%,above:0pt,below:0pt,sticky:c.kind==table,align(center,{
    set text(size:7.8pt,weight:"bold")
    set par(first-line-indent:0pt,leading:3pt,spacing:3pt)
    c
  }))
  set table(stroke:(_,y)=>(top:if y==0{.75pt}else{none},bottom:if y==0{.45pt}else{none}),align:left+top,inset:(x:2.5pt,y:2.5pt))
  show table:set text(size:7.8pt)
  show table.cell:set par(first-line-indent:0pt,justify:false,leading:3pt,spacing:3pt)
  show figure.where(kind:table): f=>context{
    let bits=f.body.fields().at("children",default:(f.body,))
    let t=bits.first()
    if f.caption==none or t.func()!=table{f}
    else{
      let tail=bits.slice(1).join()
      let no=numbering(f.numbering,..f.caption.counter.at(f.location()))
      let translation={show block:x=>if x.body.func()!=align{[Table #no #x.body]};tail}
      let note={show block:x=>if x.body.func()==align{x};tail}
      let carry=block(width:100%,above:pitch,below:pitch,breakable:measure(t).height>600pt,{
        block(width:100%,sticky:true,above:0pt,below:5pt,{f.caption; align(center, text(size:7.8pt,weight:"bold",translation))})
        t
        note
      })
      if f.scope=="parent" and f.placement!=none {place(top,scope:"parent",float:true,clearance:5pt,carry)}else{carry}
    }
  }
  set math.equation(numbering:"(1)",supplement:[式])
  body
  if s("appendix")!=[] {render-appendix(s("appendix"))}
  if not meta.is_blind {
    private-field([伦理审批　],"ethics")
    private-field([知情同意　],"consent")
    private-field([数据获取　],"data_access")
    private-field([利益冲突　],"conflict")
    private-field([作者贡献声明　],"contributions")
    if s("acknowledgements")!=[] {plain([#strong[志谢　]#s("acknowledgements")],fs:7.8pt)}
  }
  if slots.at("bib_entries",default:()).len()>0 or s("bibliography") not in ([],none) {
    block(sticky:true,plain([参考文献],fs:10.3pt,where:center,weight:"bold",gap:6pt))
    let tr=g("reference_translation").split("
").map(l=>l.split("｜")).filter(x=>x.len()==2 and x.last()!="")
    if slots.at("bib_entries",default:()).len()>0 and tr.len()>0 {
      let items=slots.bib_entries.map(e=>{
        let v=tr.find(x=>x.first()==e.key)
        if e.lang=="zh" and v!=none {e.insert("body",[#e.body#linebreak()#text(v.last(),font:latin-serif)])}
        e
      })
      set text(size:7.8pt)
      let manual = slots.at("bib_manual", default: none)
      if manual != none {render-bib(manual,size:7.8pt,leading:3pt,entry-spacing:3pt)}
      oni-bib-default(entries:items,leading:3pt,entry-spacing:3pt)
    } else {
      render-bib(s("bibliography"),size:7.8pt,leading:3pt,entry-spacing:3pt)
    }
  }
}
