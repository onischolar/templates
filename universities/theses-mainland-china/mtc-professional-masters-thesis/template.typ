#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults
  let blind=meta.is_blind
  let names=if blind{()}else{meta.authors.map(a=>a.name)}
  let get(k)=meta.at(k,default:"")
  let field(k)=if blind{""}else{get(k)}
  let slot(k)=slots.at(k,default:[])
  set document(title:meta.title,author:names)
  set text(font:zh-serif+latin-serif,size:16pt,lang:"zh",top-edge:1em,bottom-edge:0pt)
  set par(justify:true,first-line-indent:0pt,spacing:12pt,leading:12pt)
  set heading(numbering:"1.1")
  show heading: it=>block(above:8pt,below:5pt,sticky:true,text(it,weight:"bold",size:16pt))
  show figure.where(kind:image):set figure(supplement:[图],numbering:"1")
  show figure.where(kind:table):set figure(supplement:[表],numbering:"1")
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.caption:set align(center)
  show figure.caption:set text(size:10.5pt)
  let b(t)=text(t,weight:"bold",font:zh-sans)
  let cent(c,s)=align(center,text(c,size:s,weight:"bold",font:zh-sans))
  let sheet=(paper:"a4",margin:(inside:35mm,outside:25mm,top:30mm,bottom:25mm),numbering:none,header:none,footer:none)
  set text(size:12pt)
  set par(first-line-indent:(amount:2em,all:true),leading:21pt,spacing:21pt)
  let tags=(( [专业学位类别],get("discipline")),([领 域 名 称],get("field")),([研 究 方 向],get("research")))
  let names-rows=(([姓　　　名],names.join("、")),([学　　　号],field("student_id")),([指 导 教 师],field("mentor")),([合 作 导 师],field("co_mentor")))
  let rows(fields)=context {
    set par(first-line-indent:0pt,leading:5pt,spacing:0pt,justify:false)
    let long=fields.any(((k,c))=>measure(text(c,size:14pt)).width>205pt)
    // Preserve original compact rows for normal values; permit long fields to use available cover width.
    align(center,grid(columns:(135pt,if long{270pt}else{205pt}),align:left+top,row-gutter:if long{8pt}else{12pt},
      ..fields.map(((k,c))=>(text(k,size:14pt,font:zh-sans),block(width:100%,stroke:(bottom:.5pt),text(c,size:14pt)))).flatten()))
  }
  page(..sheet,{
    set par(first-line-indent:0pt)
    v(23pt)
    align(center,image(if blind{"official-mark-blind.png"}else{"official-mark.png"},alt:"绵阳师范学院校徽及中英文校名",width:343.5pt))
    v(33pt);align(center,text([专业硕士学位论文],size:31.8pt,font:zh-sans))
    v(35pt);align(center,text(meta.title,size:22pt,font:zh-sans))
    v(if blind{83pt}else{42pt})
    rows(if blind{tags}else{(..names-rows,..tags,([培养单位名称],field("school")))})
    v(if blind{80pt}else{24pt});align(center,if get("date")==""{[年　月]}else{get("date")})
  })
  if not blind{
    page(..sheet,{
      set par(first-line-indent:0pt)
      cent([学位论文答辩委员会组成],18pt)
      v(20pt)
      let roles=("主席","成员","成员","成员","成员","秘书")
      let committee=field("committee").split("\n").filter(a=>a!="")
      let data=range(6).map(i=>{
        let l=committee.at(i,default:"").replace("｜","|").split("|")
        range(5).map(c=>l.at(c,default:if c==4{roles.at(i)}else{""}))
      }).flatten()
      table(columns:(63pt,63pt,87pt,1fr,57pt),stroke:.5pt,inset:7pt,align:center+horizon,
        [姓名],[职称],[导师类型],[工作单位],[备注],..data)
      v(25pt)
      [答辩地点：#field("defense_location")　　　答辩时间：#field("defense_time")]
    })
    page(..sheet,{
      set par(first-line-indent:0pt)
      grid(columns:(1fr,1fr),align:left+horizon,[分类号　#get("ccl")  UDC　#get("udc")],[密级　#get("security")  学校代码　10639])
      context {
        let info=(..names-rows,..tags,([培养单位名称],field("school")))
        let packed=info.any(((k,c))=>measure(text(c,size:14pt)).width>205pt) or measure(text(meta.title,size:22pt)).width>430pt
        v(if packed{22pt}else{42pt});align(center,text([绵阳师范学院],size:24pt,font:zh-sans))
        v(if packed{15pt}else{25pt});align(center,text([专业硕士学位论文],size:31.8pt,font:zh-sans))
        v(if packed{30pt}else{43pt});align(center,text(meta.title,size:22pt,font:zh-sans))
        v(if packed{30pt}else{49pt});rows(info)
        v(if packed{17pt}else{25pt});align(center,field("date"))
      }
    })
    page(..sheet,{
      set text(font:latin-serif,size:16pt)
      set par(first-line-indent:0pt,justify:false,leading:8pt,spacing:8pt)
      align(center,[A Thesis Submitted to Mianyang Teachers’ College  in Partial Fulfillment of the Requirements  for the Professional Degree of  Master of #get("degree_en")])
      v(47pt);align(center,text(get("title_en"),size:22pt))
      v(48pt);align(center,[by  #text(if field("author_en")==""{names.join(", ")}else{field("author_en")},size:18pt,weight:"bold")])
      v(29pt);align(center,[Supervisor: #field("mentor_en")  #field("date_en")])
    })
    page(..sheet,align(center,image("declaration-1.png",alt:"论文独创性声明。本人郑重声明：所呈交的学位论文是我个人在导师指导下进行研究工作所取得的成果。尽我所知，除了文中特别加以标注和致谢的地方外，学位论文中不包含其他个人或集体已经发表或撰写过的研究成果，也不包含为获得绵阳师范学院或其它教育机构的学位或证书所使用过的材料。与我一同工作的同志对本研究所做的任何贡献均已在论文中作了明确的说明并表示了谢意。研究生签名、日期。\n关于论文使用授权的声明。本人在导师及校外指导教师的共同指导下完成的本硕士学位论文，知识产权归本人、绵阳师范学院和校外实践基地共有。本人完全了解绵阳师范学院有关收集、保存、使用学位论文的规定，同意学校保存或向国家有关部门或机构送交论文的纸质版和电子版，允许论文被查阅和借阅。本人授权绵阳师范学院可以将本学位论文的全部或部分内容编入有关数据库进行检索，可以采用任何复制手段保存和汇编本学位论文。本人离校后发表本学位论文中的成果时，第一署名单位应为绵阳师范学院，也可根据专业实践协议署校外指导教师所在单位为第一署名单位。",width:454pt)))
    page(..sheet,align(center,image("declaration-2.png",alt:"可选：本论文延迟若干年后公开，到期后适用本授权。（限制级及涉密学位论文请在方框内划“√”，并填写延迟公开时限。不勾选此项，默认为公开。）论文作者签名、日期；指导教师签名、日期；校外导师签名、日期。",width:454pt)))
  }
  let folio(fmt)=context{
    let p=counter(page).get().first()
    align(if calc.odd(p){right}else{left},text(counter(page).display(fmt),size:9pt))
  }
  let rule()=stack(dir:ttb,spacing:1.3pt,line(length:100%,stroke:.55pt),line(length:100%,stroke:.55pt))
  let running(t)=context{
    let c=if calc.odd(counter(page).get().first()){t}else{[绵阳师范学院硕士学位论文]}
    align(center,text(c,size:10.5pt))
    rule()
  }
  page(..sheet,footer:align(right,text([i],size:9pt)),{
    cent([目　录],16pt)
    set par(first-line-indent:0pt,leading:8pt,spacing:8pt)
    let toc(dst,t)=context{
      let m=query(dst)
      if m.len()>0{link(dst,[#t #box(width:1fr,repeat([.])) #numbering("I",counter(page).at(m.first().location()).first())]);parbreak()}
    }
    toc(<mtc-zh>,[摘要])
    toc(<mtc-en>,[Abstract])
    toc(<mtc-symbols>,[符号说明])
    outline(title:none,depth:3)
  })
  counter(page).update(1)
  let front(t,c)=page(..sheet,header:align(center,text(t,size:10.5pt))+rule(),footer:folio("I"),header-ascent:22%,footer-descent:19%,{
    cent(t,16pt);v(16pt);c
  })
  let cn-abstract=slot("abstract")
  let en-abstract=slot("abstract-en")
  if cn-abstract not in (none,[],[ ]) or meta.keywords_list.len()>0 {
    front([摘要],{
      [#metadata(none)<mtc-zh>]
      if cn-abstract not in (none,[],[ ]) {cn-abstract}
      if meta.keywords_list.len()>0{parbreak();[#b([关键词：])#meta.keywords_list.join("；")]}
    })
  }
  if en-abstract not in (none,[],[ ]) or meta.keywords_en_list.len()>0 {
    front([Abstract],{
      [#metadata(none)<mtc-en>]
      set par(first-line-indent:0pt)
      if en-abstract not in (none,[],[ ]) {en-abstract}
      if meta.keywords_en_list.len()>0{parbreak();[#b([Keywords:]) #meta.keywords_en_list.join("; ")]}
    })
  }
  if slot("symbols")!=[]{front([符号说明],{[#metadata(none)<mtc-symbols>];slot("symbols")})}
  set page(..sheet,header:context{
    let position=here().page()
    let hs=query(heading.where(level:1)).filter(h=>h.location().page()<=position)
    running(if hs.len()==0{[]}else{hs.last().body})
  },footer:folio("1"),header-ascent:22%,footer-descent:19%)
  counter(page).update(1)
  show heading.where(level:1):it=>{block(sticky:true,above:10pt,below:10pt,text(it,size:16pt,font:zh-sans,weight:"bold"))}
  show heading.where(level:2):it=>block(sticky:true,above:9pt,below:8pt,text(it,size:14pt,font:zh-sans,weight:"bold"))
  show heading.where(level:3):it=>block(sticky:true,above:7pt,below:6pt,text(it,size:12pt,font:zh-sans,weight:"bold"))
  {show heading.where(level:1): it=>{pagebreak(weak:true);it};slots.body}
  if slots.bibliography not in (none,[]){
    pagebreak(weak:true)
    heading(level:1,numbering:none)[参考文献]
    render-bib(slots.bibliography,size:10.5pt,leading:7pt,entry-spacing:7pt)
  }
  if not blind and slot("acknowledgements")!=[]{pagebreak(weak:true);heading(level:1,numbering:none)[致谢];slot("acknowledgements")}
  let render-appendix(doc, bare:none, transform:x=>x) = {
    counter(heading).update(0)
    set heading(numbering:(..args)=>{
      let ns=args.pos()
      if ns.len()==1 { "附录 " + numbering("A",ns.first()) + " " }
      else { numbering("A.1",..ns) + " " }
    },supplement:[节])
    let part(run)=if run.len()>0{context{
      let letter=numbering("A",calc.max(1,counter(heading).get().first()))
      let num(n)=letter+str(n)
      show figure.where(kind:image):set figure(numbering:num)
      show figure.where(kind:table):set figure(numbering:num)
      set math.equation(numbering:n=>"("+num(n)+")",supplement:[式])
      transform(run.join())
    }}
    let items=if doc.func()==[].func(){doc.children}else{(doc,)}
    let run=()
    if not items.any(it=>it.func()==heading and it.depth==1){
      if bare==none{heading(numbering:none)[附录]}else{bare}
      counter(heading).update(1)
      counter(figure.where(kind:image)).update(0)
      counter(figure.where(kind:table)).update(0)
      counter(math.equation).update(0)
    }
    for it in items{
      if it.func()==heading and it.depth==1{
        part(run)
        run=()
        counter(figure.where(kind:image)).update(0)
        counter(figure.where(kind:table)).update(0)
        counter(math.equation).update(0)
        it
      }else{run.push(it)}
    }
    part(run)
  }
  if slot("appendix")not in (none,[],[ ]){pagebreak(weak:true);render-appendix(slot("appendix"), bare:{pagebreak(weak:true)
    heading(level:1,numbering:none)[附录]})}
  if not blind and slot("cv")!=[]{pagebreak(weak:true);heading(level:1,numbering:none)[作者简历];slot("cv")}
}
