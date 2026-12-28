#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show: oni-academic-defaults
  let get(k)=meta.at(k,default:"")
  let has(k)=slots.at(k,default:[]) not in ([],none)
  let names=if meta.is_blind {()} else {meta.authors.map(a=>a.name)}
  let units=if meta.is_blind {()} else {meta.authors.map(a=>a.at("affiliation_list",default:()).map(x=>x.at("name",default:"")).filter(x=>x!="")).flatten().dedup()}
  let zh=(..zh-serif,..latin-serif)
  let en=(..latin-sans,..zh-serif)
  let header-font=(..latin-sans,..zh-serif)
  let lead=4.5pt
  let track=get("track")
  let digital=track=="数智化实验"
  let outreach=track=="科普实验"
  set document(title:meta.title,author:names)
  set page(paper:"a4",margin:(x:30mm,y:25mm),header:none,footer:none,numbering:none)
  set text(font:zh,size:10.5pt,lang:"zh",top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:lead,spacing:lead,justify:true)
  set heading(numbering:(..n)=>numbering("1.1",..n.pos()))
  show heading: set text(font:header-font,weight:"bold",size:10.5pt)
  show heading: set block(above:lead,below:lead)
  show heading.where(level:1): set text(size:12pt)
  show math.equation.where(block:true): set align(left)
  show math.equation.where(block:true): set block(inset:(left:4em))
  set math.equation(numbering:"(1)",number-align:right+horizon)
  show figure.where(kind:table): f=>block(width:100%,breakable:true,{
    if f.caption!=none{block(sticky:true,above:0pt,below:f.gap,f.caption)}
    show block:set block(breakable:true)
    f.body
  })
  show table.cell: set text(font:zh,size:7.5pt)
  show table.cell: set par(first-line-indent:0pt,leading:2.5pt,spacing:2.5pt,justify:false)
  show figure.caption: set align(center)
  show figure.caption: set text(font:zh,size:9pt)
  show figure.caption.where(position:top): set text(weight:"bold")
  show figure.caption: set par(first-line-indent:0pt,leading:4pt,spacing:4pt,justify:false)
  let centered(body,size,font:zh,bold:false)=align(center,{
    set par(first-line-indent:0pt,leading:5pt,spacing:5pt,justify:false)
    text(body,size:size,font:font,weight:if bold {"bold"} else {"regular"})
  })
  let abs(index,keys,subtitle,kw-title,font)={
    if has(index) or keys.len()>0 {
      set text(font:font,size:9pt)
      set par(first-line-indent:0pt,leading:6pt,spacing:6pt,justify:true)
      if has(index) {text(subtitle,weight:"bold"); slots.at(index);parbreak()}
      if keys.len()>0 {text(kw-title,weight:"bold");keys.join(if index=="abstract" {"；"} else {"; "})}
    }
  }
  centered(meta.title,16pt,font:header-font,bold:true);v(7pt)
  if names.len()>0 {centered([参赛选手：#names.map(a=>box(a)).join([，])],12pt)}
  if not meta.is_blind {
    if get("advisers")!="" {centered([指导教师：#get("advisers")],12pt)}
    if units.len()>0 {centered(units.join("；"),9pt)}
  }
  abs("abstract",meta.keywords_list,[摘要：],[关键词：],header-font)
  let en-title=meta.at("title_en",default:"")
  if en-title!="" or has("abstract-en") {
    v(11pt)
    if en-title!="" {centered(en-title,16pt,font:en,bold:true)}
    if not meta.is_blind {
      if get("rom_author")!="" {centered(get("rom_author"),10.5pt,font:en)}
      if get("rom_advisers")!="" {centered([Academic Advisor: #get("rom_advisers")],10.5pt,font:en)}
      if get("english_location")!="" {centered(get("english_location"),9pt,font:en)}
    }
    abs("abstract-en",meta.at("keywords_en_list",default:()),[Abstract: ],[Key Words: ],en)
  }
  v(8pt)
  let sec(k,title,level:1)=if has(k) {if k=="introduction"{let intro-content=slots.at(k)
    let intro-nodes=if intro-content.has("children"){intro-content.children}else{(intro-content,)}
    let intro-titled=intro-nodes.any(it=>it.func()==heading and it.depth==1)
    if not intro-titled{heading(level:level,title)};intro-content}else{heading(level:level,title);slots.at(k)}}
  sec("introduction",[引言])
  if digital {sec("digital-design",[数字化设计方案])}
  else if slots.at("digital-design",default:none) not in (none, [], [ ], "") {
    block(above:5pt,inset:5pt,stroke:.5pt,[数字化设计方案属于数智化实验赛道，请选择“数智化实验”查看。])
  }
  let experiment=(
    ("experiment-principle",[实验原理]),
    ("experiment-material",[试剂或材料]),
    ("experiment-instrument",[仪器和表征方法]),
    ("experiment-method",if outreach or digital {[实验步骤/方法/现象]} else {[实验步骤/方法]}),
  )
  if experiment.any(((key,_))=>has(key)) {
    heading[实验部分]
    for (key,title) in experiment {sec(key,title,level:2)}
  }
  slots.body
  if outreach {sec("outreach-plan",[科普展示和互动方案])}
  else if not digital {sec("results-and-discussion",[结果与讨论])}
  if (digital or outreach) and slots.at("results-and-discussion",default:none) not in (none, [], [ ], "") {
    block(above:5pt,inset:5pt,stroke:.5pt,[结果与讨论属于常规实验赛道；本赛道请将相关内容填入对应的设计方案或科普展示和互动方案。])
  }
  if not outreach and slots.at("outreach-plan",default:none) not in (none, [], [ ], "") {
    block(above:5pt,inset:5pt,stroke:.5pt,[科普展示和互动方案属于科普实验赛道，请选择“科普实验”查看。])
  }
  sec("conclusion",[结语])
  sec("innovation-statement",if outreach or digital {[特点/特色/创新性声明]} else {[创新性/特点/特色声明]})
  if slots.bibliography not in (none,[]) {
    block(above:lead,below:lead,sticky:true,text([参考文献],font:header-font,size:9pt,weight:"bold"))
    render-bib(slots.bibliography)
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
      show math.equation.where(block:true):set math.equation(numbering:n=>"("+num(n)+")",supplement:[式])
      transform(run.join())
    }}
    let items=if doc.func()==[].func(){doc.children}else{(doc,)}
    let run=()
    if not items.any(it=>it.func()==heading and it.depth==1){
      if bare==none{heading(numbering:none)[附件]}else{bare}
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
  if "appendix" in slots{render-appendix(slots.appendix,bare:{heading(numbering:none,outlined:false)[附件]})}
}
