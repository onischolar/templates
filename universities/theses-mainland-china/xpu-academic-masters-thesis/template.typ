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
  let sheet=(paper:"a4",margin:(x:26mm,top:30mm,bottom:25mm),numbering:none,header:none,footer:none)
  set text(size:12pt)
  set par(first-line-indent:(amount:2em,all:true),leading:8.2pt,spacing:8.2pt)
  let fields=(
    ([作者姓名：],names.join("、")),([指导教师：],[#field("mentor")　（#field("mentor_rank")）]),
    ([合作导师：],field("co_mentor")),([培养单位：],field("school")),([学科门类：],get("discipline")),([学科名称：],get("subject")),
  )
  page(..sheet,{
    set par(first-line-indent:0pt)
    v(24pt)
    align(center,grid(columns:(62.4pt,214.2pt),gutter:41pt,align:center+horizon,image("crest.png",alt:"西安工程大学校徽",width:62.4pt),image("wordmark.png",alt:"西安工程大学中英文校名",width:214.2pt)))
    v(29pt);cent([硕士学位论文],42pt)
    v(39pt);cent(meta.title,22pt)
    v(81pt)
    align(center,grid(columns:(96pt,250pt),row-gutter:12pt,align:left+horizon,
      ..fields.map(((k,v))=>(text(k,size:16pt,weight:"bold",font:zh-sans),text(v,size:16pt))).flatten()))
    v(23pt);align(center,text(field("date"),size:16pt,weight:"bold"))
  })
  if not blind{
    page(..sheet,{
      set par(first-line-indent:0pt)
      grid(columns:(1fr,auto),align:left+horizon,[学校代码　10709],[中图分类号　#get("ccl")])
      v(45pt);align(center,image("title-mark.png",alt:"西安工程大学校名",width:181.5pt))
      v(19pt);cent([硕士学位论文],27.8pt)
      v(52pt);cent(meta.title,18pt)
      v(16pt);align(center,text(get("title_en"),size:15pt))
      v(76pt)
      set text(size:16pt)
      grid(columns:(auto,1fr,auto,1fr),column-gutter:5pt,align:left+top,
        [作者姓名：],names.join("、"),[学　号：],field("student_id").clusters().chunks(8).map(cs=>cs.join()).join(sym.zws))
      parbreak()
      [指导教师：#field("mentor")　（#field("mentor_rank")）]
      parbreak()
      [合作导师：#field("co_mentor")]
      parbreak()
      grid(columns:(auto,1fr,auto,1fr),column-gutter:5pt,align:left+top,
        [学科名称：],get("subject"),[申请学位：],get("degree"))
      parbreak()
      [答辩委员会主任委员：#field("chair")]
      parbreak()
      [答辩日期：#field("defense_date")]
    })
    page(..sheet,align(center,image("declaration-official.png",alt:"学位论文独创性声明（1）。本人郑重声明：所呈交的学位论文是本人在导师的指导下，独立进行研究工作所取得的成果。除文中已经注明引用的内容外，本论文不包含任何其他个人或集体已经发表或撰写过的作品成果。对本文的研究做出重要贡献的个人和集体，均已在文中以明确方式标明。本人如违反上述声明，愿意承担因论文成果不实产生的法律纠纷，并接受学校因此对我的处理。学位论文作者签名、日期。\n学位论文独创性声明（2）。本人声明：研究生所提交的本篇学位论文已经本人审阅，确系在本人指导下由该生独立完成的研究成果。本人如违反上述声明，愿意接受学校按照有关规定做出的任何处理。指导教师签名、日期。\n学位论文版权使用授权书。本学位论文作者完全了解学校有关保留、使用学位论文的规定，同意学校保留并向国家有关部门或机构送交论文的复印件和电子版，允许论文被查阅和借阅。本人授权西安工程大学教学目的使用本学位论文，将全部或部分内容编入有关数据库进行检索，可以采用影印、缩印或扫描等复制手段保存和汇编本学位论文。本学位论文属于：空白填写处。学位论文作者签名、日期；指导教师签名、日期。",width:448pt)))
  }
  let blank-verso(loc)=calc.even(loc.page()) and query(<xpu-recto>).any(x=>x.location().page()+1==loc.page())
  let folio(fmt)=context{
    let p=counter(page).get().first()
    if fmt!="1" or (not blank-verso(here()) and query(<xpu-main-start>).any(x=>x.location().page()<=here().page())){align(if calc.odd(p){right}else{left},text(counter(page).display(fmt),size:10.5pt))}
  }
  let running(t)=context {
    let v=if calc.odd(counter(page).get().first()){t}else{[西安工程大学硕士学位论文]}
    align(center,text(v,size:10.5pt))
    line(length:100%,stroke:.5pt)
  }
  let frontpart(t,c,fmt:"I")={
    set page(..sheet,header:align(center,text(t,size:10.5pt))+line(length:100%,stroke:.5pt),footer:folio(fmt),header-ascent:31%,footer-descent:28%)
    v(11pt);cent(t,18pt)
    v(11pt)
    c
  }
  let authored-en=if field("author_en")!=""{field("author_en")}else{names.join(", ")}
  counter(page).update(1)
  if slot("abstract") not in (none,[],[ ]) or meta.keywords_list.len()>0 {
  frontpart([摘　要],{
    [#metadata(none)<xpu-zhabs>]
    if "abstract" in slots{slots.abstract}
    if meta.keywords_list.len()>0{parbreak();[#b([关键词：])#meta.keywords_list.join("；")]}
    if get("paper_type")!=""{parbreak();[#b([论文类型：])#get("paper_type")]}
  })
  }
  if slot("abstract-en") not in (none,[],[ ]) or meta.keywords_en_list.len()>0 {
  frontpart([ABSTRACT],{
    [#metadata(none)<xpu-enabs>]
    if "abstract-en" in slots{slot("abstract-en")}
    if not blind{
      align(right,[Author(#get("subject"))　#authored-en  Directed by　#field("mentor_en")])
    }
    if meta.keywords_en_list.len()>0{[#b([KEY WORDS:]) #meta.keywords_en_list.join("; ")]}
  })
  }
  frontpart([目　录],{
    let toc(dst,t)=context{let m=query(dst);if m.len()>0{link(dst,[#t #box(width:1fr,repeat([.])) #numbering("I",counter(page).at(m.first().location()).first())]);parbreak()}}
    toc(<xpu-zhabs>,[摘要]);toc(<xpu-enabs>,[ABSTRACT]);outline(title:none,depth:3)
  })
  set page(..sheet,header:context{
    let position=here().page()
    let headings=query(heading.where(level:1)).filter(h=>h.location().page()<=position)
    let top=if headings.len()==0{[]}else{
      let h=headings.last()
      if h.numbering==none{h.body}else{[#numbering(h.numbering,..counter(heading).at(h.location())) #h.body]}
    }
    if not blank-verso(here()) and query(<xpu-main-start>).any(x=>x.location().page()<=here().page()){running(top)}
  },footer:folio("1"),header-ascent:31%,footer-descent:28%)
  pagebreak(weak:true,to:"odd")
  counter(page).update(1)
  [#metadata(none)<xpu-main-start>]
  set heading(numbering:"1.1")
  show heading.where(level:1): it=>{
    block(width:100%,above:15pt,below:14pt,sticky:true,
      align(center,text(it,size:18pt,font:zh-sans,weight:"bold")))
  }
  show heading.where(level:2): it=>block(above:9pt,below:8pt,sticky:true,text(it,size:15pt,font:zh-sans))
  show footnote.entry:set text(size:10.5pt)
  {show heading.where(level:1): it=>{
    [#metadata(none)<xpu-recto>];pagebreak(weak:true,to:"odd")
    block(width:100%,sticky:true,above:15pt,below:14pt,
      align(center,text(size:18pt,font:zh-sans,weight:"bold",context {
        if it.numbering!=none{counter(heading).display(it.numbering);h(.5em)}
        it.body
      })))
  };slots.body}
  if slots.bibliography not in (none,[]){
    [#metadata(none)<xpu-recto>];pagebreak(weak:true,to:"odd")
    heading(level:1,numbering:none)[参考文献]
    render-bib(slots.bibliography,size:10.5pt,leading:7pt,entry-spacing:7pt)
  }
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
    heading(level:1,numbering:none)[附　录]})}
  if not blind and slot("acknowledgements")!=[]{pagebreak(weak:true);heading(level:1,numbering:none)[致　谢];slot("acknowledgements")}
  if not blind and slot("publications")!=[]{pagebreak(weak:true);heading(level:1,numbering:none)[攻读学位期间取得的研究成果];slot("publications")}
}
