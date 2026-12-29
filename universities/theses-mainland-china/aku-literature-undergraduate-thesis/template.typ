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
  let sheet=(paper:"a4",margin:(x:31.75mm,y:25.4mm),numbering:none,header:none,footer:none)
  set text(size:12pt)
  set par(first-line-indent:(amount:2em,all:true),leading:8pt,spacing:8pt)
  set footnote(numbering:"①")
  show footnote.entry:set text(size:10.5pt)
  page(..sheet,{
    set par(first-line-indent:0pt)
    if field("student_id")!="" {
      place(top+left,dx:0pt,dy:0pt,[#text(font:zh-sans,size:14pt,weight:"bold")[学号：]#text(font:zh-serif,size:12pt,field("student_id"))])
    }
    v(113pt)
    align(center,grid(columns:(90pt,153pt),align:center+horizon,image("crest.png",alt:"安康学院校徽",width:90pt),image("wordmark.png",alt:"安康学院校名",width:153pt)))
    v(37pt);align(center,text([#get("cohort") 届本科毕业论文（设计）],size:27pt,weight:"bold"))
    v(58pt)
    align(center,text([题目：#meta.title],size:16pt,weight:"bold"))
    if get("subtitle")!=""{align(center,text(get("subtitle"),size:14pt))}
    v(43pt)
    let pairs=(([二　级　学　院],[文学与传媒学院]),([专　业　班　级],field("class_name")),([学　生　姓　名],names.join("、")),([指导教师（职称）],field("mentor")),([提　交　时　间],field("date")))
    align(center,grid(columns:(122pt,177pt),row-gutter:12pt,align:left+horizon,
      ..pairs.map(((a,c))=>(text(a,size:14pt,weight:"bold"),align(center,text(c,size:14pt,weight:"bold")))).flatten()))
  })
  let foot=context align(center,text(size:10.5pt,counter(page).display("1")))
  if not blind{
    counter(page).update(1)
    page(..sheet,footer:foot,align(center,image("declaration.png",alt:"本科毕业论文（设计）。本人声明所呈交的本科毕业论文（设计）是我个人在指导教师的指导下独立进行研究工作取得的研究结果。尽我所知，除文中已经注明引用的内容和致谢的地方外，本论文（设计）不包含其他个人或集体已经发表或撰写过的研究成果，也不包含本人或他人已申请学位或其他用途使用过的成果。对本论文（设计）的研究做出重要贡献的个人和集体，均已在文中作了明确说明并表示谢意。如违反此声明，一切后果与法律责任均由本人承担。学生签名、日期。\n本科毕业论文（设计）。本人在指导教师的指导下所完成的本科毕业论文（设计）及相关成果，知识产权归属安康学院。本人同意安康学院保存或向国家有关部门或机构送交论文的纸质版和电子版，允许论文（设计）被查阅和借阅。本人保证，在毕业离开安康学院后，发表或者使用本毕业论文（设计）及其相关的工作成果时，将以安康学院为第一署名单位，否则，愿意按《中华人民共和国著作权法》等有关规定接受处理并承担法律责任。学生签名、日期；指导教师签名、日期。",width:427pt)))
  }
  page(..sheet,footer:foot,{
    v(10pt)
    align(center,text(meta.title,size:16pt,weight:"bold"))
    if get("subtitle")!=""{align(center,text([——#get("subtitle")],size:16pt))}
    if not blind{
      v(11pt);align(center,text(names.join("、"),size:14pt,font:zh-kai))
      align(center,text([（安康学院 文学与传媒学院，陕西 安康 725000）],size:14pt,font:zh-kai))
    }
    v(15pt)
    set text(font:zh-kai+latin-serif)
    if "abstract" in slots{[摘　要：];parbreak();slots.abstract}
    if meta.keywords_list.len()>0{parbreak();[关键词：#meta.keywords_list.join("；")]}
  })
  if "abstract-en" in slots or get("title_en")!=""{
    page(..sheet,footer:foot,{
      set text(font:latin-serif+zh-serif)
      v(10pt)
      align(center,text(get("title_en"),size:14pt,weight:"bold"))
      if not blind{
        let n=if field("author_en")==""{names.join(", ")}else{field("author_en")}
        align(center,text(n,size:12pt,weight:"bold"))
        align(center,text([School of Literature and Media, Ankang University, Ankang, Shaanxi 725000],size:12pt,weight:"bold"))
      }
      v(14pt)
      set par(first-line-indent:0pt)
      if "abstract-en" in slots{[Abstract: #slot("abstract-en")]}
      if meta.keywords_en_list.len()>0{parbreak();[Key Words: #meta.keywords_en_list.join("; ")]}
    })
  }
  page(..sheet,{
    align(center,text([目　录],size:16pt,weight:"bold"))
    v(17pt)
    set par(first-line-indent:0pt)
    outline(title:none,depth:3)
  })
  set page(..sheet,footer:foot)
  counter(page).update(1)
  set heading(numbering:(..ns)=>{
    let n=ns.pos()
    if n.len()==1{numbering("一、",n.last())}
    else if n.len()==2{numbering("（一）",n.last())}
    else if n.len()==3{numbering("1.",n.last())}
    else{numbering("（1）",n.last())}
  })
  show heading: it=>block(above:if it.level==1{10pt}else{4pt},below:4pt,sticky:true,text(it,size:if it.level==1{14pt}else{12pt},weight:"bold",font:zh-serif))
  let section(t,c,owned-heading:false)=if c!=[]{
    let slot-nodes=if owned-heading{if c.has("children"){c.children}else{(c,)}}else{()}
    let owned-root=if owned-heading{slot-nodes.position(it=>it.func()==heading and (it.fields().at("level",default:auto)==1 or (it.fields().at("level",default:auto)==auto and it.fields().at("depth",default:1)==1)))}
    let remaining-slot=if owned-root==none{c}else{(slot-nodes.slice(0,owned-root)+slot-nodes.slice(owned-root+1)).join()}
if owned-root==none{heading(level:1,numbering:none,t)}else{{set heading(numbering:none);slot-nodes.at(owned-root)}};remaining-slot}
  section([引言],slot("introduction"),owned-heading:true)
  slots.body
  section([结语],slot("conclusion"))
  if slots.bibliography not in (none,[]){
    heading(level:1,numbering:none)[参考文献]
    render-bib(slots.bibliography,size:10.5pt,leading:9.5pt,entry-spacing:9.5pt)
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
  if slot("appendix")not in (none,[],[ ]){render-appendix(slot("appendix"))}
  if not blind{section([致　谢],slot("acknowledgements"))}
}
