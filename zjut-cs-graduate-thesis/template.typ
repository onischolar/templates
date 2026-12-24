#import "/__oni__/bib.typ": render-bib
#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": oni-bib-default
#let oni-template(meta:(:),slots:(:))={
  let ug=false
  let g(k)=meta.at(k,default:"")
  let blind=meta.is_blind
  let p(k)=if blind{""}else{g(k)}
  let names=if blind{()}else{meta.authors.map(a=>a.name)}
  let name=names.join("、")
  let school="浙江工业大学"
  let en-school="Zhejiang University of Technology"
  let doc=not ug and g("doctoral")==true
  let pro=not ug and g("professional")==true
  let degree=if doc{"博士"}else{"硕士"}
  let dtype=if pro{"专业学位"}else{"学术学位"}
  let face=latin-serif+zh-serif
  let sans=latin-serif.slice(0, -2) + zh-sans
  let margin=if ug{(top:30mm,bottom:25mm,left:25mm,right:20mm)}else{(top:25.4mm,bottom:25.4mm,x:31.7mm)}
  let nodes(c)=if c.func()==[].func(){c.children}else{(c,)}
  let body=nodes(slots.body)
  let root(x)=x.func()==heading and (x.fields().at("level",default:auto)==1 or (x.fields().at("level",default:auto)==auto and x.fields().at("depth",default:1)==1))
  let chapter(..xs)={
    let q=xs.pos();let i=q.last()
    if q.len()==1{[第#numbering("一",i)章]}else if q.len()==4{("" ,"⑴","⑵","⑶","⑷","⑸","⑹","⑺","⑻","⑼","⑽").at(i,default:[（#i）])}
    else if q.len()>=5{("","①","②","③","④","⑤","⑥","⑦","⑧","⑨","⑩").at(i,default:[（#i）])}else{numbering("1.1",..q)}
  }
  let cen(c,n:12pt,f:face,w:"regular")=align(center,{set par(first-line-indent:0pt,spacing:0pt,leading:n*.25,justify:false);text([#c],font:f,size:n,weight:w)})
  let txt(c,n:12pt,f:face,w:"regular")=align(left,{set par(first-line-indent:0pt,spacing:0pt,leading:n*.25,justify:false);text([#c],font:f,size:n,weight:w)})
  let leaf(c,m:margin)=page(paper:"a4",margin:m,header:none,footer:none,numbering:none,{set par(spacing:0pt);c})
  let new()=pagebreak(weak:true)
  let title(t,c,listed:true)={new();heading(t,numbering:none,outlined:listed);c}
  let logo(w,b)=align(center,grid(columns:(auto,auto),align:horizon,column-gutter:3mm,image("seal.png",width:b),image("wordmark.png",width:w)))
  let field(t)=block(width:100%,inset:(bottom:2pt),stroke:(bottom:.5pt),cen(t,n:15pt,f:zh-kai,w:"bold"))
  let form(rows)=grid(columns:(36mm,1fr),row-gutter:9pt,align:horizon,..rows.map(((k,v))=>(txt(k,n:15pt,w:"bold"),field(v))).flatten())
  let advisor=[#p("advisor")　#p("advisor_rank")]
  let second=[#p("co_advisor")　#p("co_advisor_rank")]
  let major=g("major")
  let department=if p("department")=="" and not blind and ug{"物理学院"}else{p("department")}
  show:oni-academic-defaults
  set document(author:names,title:meta.title)
  set text(font:face,size:12pt,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),justify:true,leading:3pt,spacing:3pt)
  if not blind and g("cover_pdf")!=""{oni-embed-pdf-pages(g("cover_pdf"),pages:(1,))}
  else{leaf({
    v(if ug{41pt}else{55pt});logo(88.4mm,22.2mm);v(if ug{46pt}else{35pt})
    cen(if ug{"本科生毕业论文（设计）"}else{degree+dtype+"论文"},n:if ug{22pt}else{36pt},f:zh-sans,w:"bold")
    v(if ug{60pt}else{85pt})
    if ug{grid(columns:(27mm,1fr),align:horizon,txt([题目：],n:16pt,f:sans),block(width:100%,stroke:(bottom:.5pt),cen(meta.title,n:16pt,f:sans,w:"bold")))}
    else{cen(meta.title,n:16pt,f:sans,w:"bold")}
    v(if ug{56pt}else{33pt})
    form(if ug{
      (("学　　院：",department),("专　　业：",major),("班　　级：",p("class_name")),("学　　号：",p("student_id")),("学生姓名：",name),("指导老师：",advisor),("提交日期：",g("date")))
    }else{
      (("作者姓名",name),("指导教师",advisor)) + (if p("co_advisor")!=""{((if pro{"合作导师"}else{"第二导师"},second),)}else{()}) + ((if pro{"专业学位类别"}else{"一级学科名称"},major),) + (if g("major_second")!=""{((if pro{"专业学位领域"}else{"二级学科名称"},g("major_second")),)}else{()}) + (("学位类型",dtype),("培养类别",g("training")),("所在学院",department))
    })
    if not ug{v(16pt);cen([提交日期：#g("date")],n:14pt)}
  },m:(top:23mm,bottom:16mm,x:if ug{48mm}else{40mm}))}
  if not ug{
    set text(font:latin-serif)
    if not blind and g("cover_en_pdf")!=""{oni-embed-pdf-pages(g("cover_en_pdf"),pages:(1,))}
    else{leaf({
      v(35pt);cen(g("title_en"),n:16pt,f:latin-serif,w:"bold");v(28pt)
      for t in ("Dissertation Submitted to",en-school,"in partial fulfillment of the requirement","for the degree of",g("degree_en")){cen(t,n:14pt,f:latin-serif);v(14pt)}
      align(center,image("seal.png",width:32mm));v(18pt)
      if not blind{
        cen([by],n:14pt,f:latin-serif);v(8pt);cen(p("author_en"),n:14pt,f:latin-serif);v(20pt)
        cen([Dissertation Supervisor: #p("advisor_en")],n:14pt,f:latin-serif)
        if p("co_advisor_en")!=""{v(8pt);cen([Associate Supervisor: #p("co_advisor_en")],n:14pt,f:latin-serif)}
      }
      v(28pt);cen(g("date_en"),n:14pt,f:latin-serif)
    })}
  }
  if not blind{
    if g("declaration_pdf")!=""{oni-embed-pdf-pages(g("declaration_pdf"),pages:(1,))}
    else{leaf({
      v(if ug{44pt}else{52pt})
      if ug{
        cen(school,n:18pt,f:sans,w:"bold");v(12pt);cen([本科生毕业论文（设计、创作）诚信承诺书],n:18pt,f:sans,w:"bold");v(25pt)
        [本人慎重承诺和声明：]
        for (i,t) in (
          "本人在毕业论文（设计）撰写过程中，严格遵守学校有关规定，恪守学术规范，所呈交的毕业论文（设计）是在指导教师指导下独立完成的；",
          "毕业论文（设计）中无抄袭、剽窃或不正当引用他人学术观点、思想和学术成果，无虚构、篡改试验结果、统计资料、伪造数据和运算程序等情况；",
          "本人严格按照浙江工业大学本科生毕业论文（设计）教学工作规范相关规定使用AI工具，未用于选题设计、创新方法构建、数据生成、结论总结等核心学术环节，AI工具使用情况详见附页；",
          "若有违反学术纪律的行为，本人愿意承担一切责任，并接受学校按有关规定给予的处理。",
        ).enumerate(){v(10pt);[#(i+1).　#t]}
        v(24pt);align(right,[学生（签名）：　　　　　　　#linebreak()　　　　年　　月　　日])
      }else{
        cen([浙江工业大学学位论文原创性声明],n:16pt,f:sans,w:"bold");v(15pt)
        [本人郑重声明：所提交的学位论文是本人在导师的指导下，独立进行研究工作所取得的研究成果。除文中已经加以标注引用的内容外，本论文不包含其他个人或集体已经发表或撰写过的研究成果，也不含为获得浙江工业大学或其它教育机构的学位证书而使用过的材料。对本文的研究作出重要贡献的个人和集体，均已在文中以明确方式标明。本人承担本声明的法律责任。]
        v(22pt);txt([作者签名：　　　　　　　　　　 日期：　　 年　　月]);v(32pt)
        cen([学位论文版权使用授权书],n:16pt,f:sans,w:"bold");v(15pt)
        [本学位论文作者完全了解学校有关保留、使用学位论文的规定，同意学校保留并向国家有关部门或机构送交论文的复印件和电子版，允许论文被查阅和借阅。本人授权浙江工业大学可以将本学位论文的全部或部分内容编入有关数据库进行检索，可以采用影印、缩印或扫描等复制手段保存和汇编本学位论文。]
        v(9pt)
        txt([本学位论文属于：　1、保密□，在一年解密后适用本授权书。#linebreak()　　　　　　　　　2、保密□，在二年解密后适用本授权书。#linebreak()　　　　　　　　　3、保密□，在三年解密后适用本授权书。#linebreak()　　　　　　　　　4、不保密□。#linebreak()（请在以上相应方框内打“√”）])
        v(15pt);txt([作者签名：　　　　　　　　　　 日期：　　 年　　月#linebreak()导师签名：　　　　　　　　　　 日期：　　 年　　月])
      }
    })}
    if ug and "ai-disclosure" in slots{leaf({cen([AI工具使用情况],n:16pt,f:sans,w:"bold");v(18pt);slots.at("ai-disclosure")})}
    if ug{
      if g("task_pdf")!=""{oni-embed-pdf-pages(g("task_pdf"),pages:(1,))}
      else{leaf({
        cen([浙 江 工 业 大 学],n:18pt,f:sans,w:"bold");v(13pt)
        cen([本科生毕业论文（设计）任务书],n:18pt,f:sans,w:"bold");v(18pt)
        txt([专 业：#major　班 级：#p("class_name")　学生姓名/学号：#name / #p("student_id")]);v(14pt)
        for (key,label) in (("task_title","一．论文（设计）题目"),("task_goals","二．主要任务与目标"),("task_content","三．主要内容与基本要求"),("task_schedule","四．计划进度"),("task_refs","五．主要参考文献")){
          txt([#label：#(if key=="task_title"{meta.title}else{g(key)})]);v(16pt)
        }
        txt([任务书下发日期　　年　　月　　日#linebreak()论文（设计）工作自　　年　　月　　日至　　年　　月　　日]);v(30pt)
        txt([论文（设计）指导教师（签名）　　　学科（方向）负责人（签名）#linebreak()主管院长（签名）])
      })}
    }
  }
  if not ug{
    if not blind and g("title_pdf")!=""{oni-embed-pdf-pages(g("title_pdf"),pages:(1,))}
    else{leaf({
      grid(columns:(1fr,1fr),row-gutter:6pt,txt([中图分类号　#g("classification")],n:10.5pt),txt([学校代码　10337],n:10.5pt),txt([UDC　#g("udc")],n:10.5pt),txt([密级　#g("confidentiality")],n:10.5pt),grid.cell(colspan:2,txt([研究生类别　#g("training")],n:10.5pt)))
      v(42pt);logo(63.5mm,12.4mm);v(19pt);cen(degree+"学位论文",n:20pt,f:sans,w:"bold");v(53pt)
      cen(meta.title,n:16pt,f:sans,w:"bold");v(19pt);cen(g("title_en"),n:16pt,f:latin-serif);v(28pt)
      grid(columns:(1fr,1fr),column-gutter:8pt,row-gutter:12pt,
        txt([作者姓名　#name],n:14pt),txt([第一导师　#advisor],n:14pt),txt([学位类型　#dtype],n:14pt),txt([#(if pro{"合作导师"}else{"第二导师"})　#second],n:14pt),
        txt([学科专业　#major],n:14pt),txt([培养单位　#department],n:14pt),txt([研究方向　#g("research")],n:14pt),txt([答辩委员会主席　#p("chair")],n:14pt))
      v(50pt);txt([答辩日期：#g("defense_date")],n:14pt)
    })}
  }
  let pg(loc)={
    let a=query(<zjut-front>).at(0,default:none);let b=query(<zjut-body>).at(0,default:none)
    let main=b!=none and loc.page()>=b.location().page();let first=if main{b}else{a}
    numbering(if main{"1"}else{"I"},if first==none{1}else{calc.max(1,loc.page()-first.location().page()+1)})
  }
  let filler(loc)={
    let a=query(<zjut-front-end>).first(default:none);let b=query(<zjut-body>).first(default:none)
    let empty=not ("abstract" in slots or "abstract-en" in slots or body.any(root) or "symbols" in slots)
    a!=none and b!=none and loc.page() < b.location().page() and (loc.page()>a.location().page() or (empty and loc.page()==a.location().page()))
  }
  let head=context if not filler(here()){
    set par(spacing:0pt)
    let cap=if ug{[浙江工业大学本科生毕业论文（设计）]}else if calc.odd(here().page()){meta.title}else{school + degree + "学位论文"}
    cen(cap,n:if ug{9pt}else{10.5pt});v(4pt);line(length:100%,stroke:if ug{.5pt}else{.75pt})
  }
  set page(paper:"a4",margin:margin,header:head,header-ascent:6mm,footer:context if not filler(here()){cen(pg(here()),n:if ug{10.5pt}else{9pt},f:latin-serif)},footer-descent:if ug{0mm}else{4mm},numbering:none)
  let split-text(c)={
    let a=[];let b=none
    for j in nodes(c){if b!=none{b+=j}else if j.func()==text and j.text.contains("｜"){let z=j.text.split("｜");a+=text(z.first());b=text(z.slice(1).join("｜"))}else{a+=j}}
    (a,b)
  }
  set heading(numbering:chapter)
  show heading:it=>{
    let d=it.level
    let htext=split-text(it.body).first()
    let hlabel=if it.numbering==none{htext}else{context [#counter(heading).display(it.numbering)#h(1em)#htext]}
    set par(first-line-indent:0pt,leading:3pt,spacing:0pt,justify:d>1)
    let n=(16pt,14pt,12pt).at(d - 1,default:12pt)
    align(if d==1{center}else{left},block(above:if d==1{16pt}else if d==2{24pt}else{0pt},
      below:if d==1{32pt}else if d==2{12pt}else{0pt},sticky:true,
      text(hlabel,font:if d<=3{sans}else{face},size:n,weight:if d<=3{if it.body==[ABSTRACT]{"regular"}else{"bold"}}else{"regular"})))
  }
  let kw(t,k,sep,f)=if k.len()>0{v(12pt);block({set par(first-line-indent:0pt);text(t,font:f,weight:"bold");k.join(sep)})}
  [#metadata(none)<zjut-front>]
  if "abstract" in slots{
    v(12pt);cen(meta.title,n:16pt,f:sans,w:"bold")
    if ug and not blind{v(13pt);cen([学生姓名：#name　　指导教师：#advisor]);v(10pt);cen([#school #department])}
    v(17pt);heading([摘　　要],numbering:none);slots.abstract;kw([关键词：],meta.keywords_list,"，",sans)
  }
  if "abstract-en" in slots{
    new();set text(font:latin-serif,lang:"en")
    v(12pt);pad(x:32pt,cen(upper(g("title_en")),n:16pt,f:latin-serif))
    if ug and not blind{v(13pt);cen([Student: #p("author_en")　Advisor: #p("advisor_en")],f:latin-serif);v(8pt);cen(p("department_en"),f:latin-serif);cen(en-school,f:latin-serif)}
    v(29pt);heading([ABSTRACT],numbering:none);slots.at("abstract-en");kw([KEY WORDS: ],meta.keywords_en_list.map(lower),", ",latin-serif)
  }
  let out(target,depth:3,english:false)={
    show outline.entry:it=>{
      let (a,b)=split-text(if it.element.func()==heading{it.element.body}else{it.body()})
      let loc=it.element.location();let label=if not english{a}else if b!=none{b}else{
        let trans=(("摘　　要","ABSTRACT"),("目　　录","CONTENTS"),("插图清单","LIST OF FIGURES"),("表格清单","LIST OF TABLES"),("符号说明","SYMBOLS"),("参考文献","REFERENCES"),("致　　谢","ACKNOWLEDGEMENTS"),("作者简介","AUTHOR BIOGRAPHY"),("学位论文数据集","THESIS DATASET"),("索引","INDEX"))
        let plain=nodes(a).filter(j=>j.func()==text).map(j=>j.text).join();let q=trans.find(((k,v))=>k==plain)
        if q==none{a}else{text(q.last())}
      }
      let prefix=if english and it.element.func()==heading and it.element.level==1 and it.element.numbering!=none{context [Chapter #counter(heading).at(loc).first()]}else{it.prefix()}
      link(loc,it.indented(prefix,[#label#h(.2em)#box(width:1fr,it.fill)#h(.2em)#context pg(loc)]))
    }
    outline(title:none,target:target,depth:depth,indent:2em)
  }
  if body.any(root){title([目　　录],out(heading))}
  if not ug and g("bilingual_contents")==true and body.any(root){title([CONTENTS],out(heading,english:true),listed:false)}
  if g("lists")==true and body.any(root){context {
    if query(figure.where(kind:image)).len()>0{title(if ug{[图目录]}else{[插图清单]},out(figure.where(kind:image)))}
    if query(figure.where(kind:table)).len()>0{title(if ug{[表目录]}else{[表格清单]},out(figure.where(kind:table)))}
  }}
  if "symbols" in slots{title([符号说明],slots.symbols)}
  [#metadata(none)<zjut-front-end>]
  if ug{new()}else{pagebreak(weak:true,to:"odd")}
  [#metadata(none)<zjut-body>];counter(heading).update(0)
  set figure.caption(separator:h(2em))
  show figure.caption:set align(center)
  show figure.caption:set text(font:face,size:10.5pt,weight:"bold")
  show figure.caption:set par(first-line-indent:0pt,leading:(10.5pt / 4))
  show figure.caption:it=>{
    let (cn,en)=split-text(it.body)
    if en==none or it.numbering==none{it}else{context{
      let n=it.counter.display(it.numbering);let t=it.kind==table
      let (english,unit)=split-text(en)
      cen([#(if t{"表"}else{"图"})#n#h(2em)#cn],n:10.5pt,w:"bold")
      cen([#(if t{"Table"}else{"Figure"}) #n#h(2em)#english],n:10.5pt,w:"bold")
      if t and unit!=none{align(right,block({set par(first-line-indent:0pt);text(unit,font:face,size:10.5pt,weight:"regular")}))}
    }}
  }
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:image): it => align(center, block(width:100mm, it))
  show figure.where(kind:table):f=>{
    show table:it=>{
      let first=it.children.at(0,default:none)
      if first!=none and first.func()==table.header and not it.children.any(k=>k.func()==table.hline){
        let n=first.children.len()
        let repeat=table.cell(colspan:n,inset:0pt,context if here().page()>f.location().page() and f.numbering!=none{
          let q=numbering(f.numbering,..counter(figure.where(kind:table)).at(f.location()))
          let (a,b)=split-text(f.caption.body)
          cen([表#q#h(2em)#a（续表）],n:10.5pt,w:"bold")
          if b!=none{let (btext,unit)=split-text(b);cen([Table #q#h(2em)#btext (continued)],n:10.5pt,w:"bold");if unit!=none{align(right,text(unit,font:face,size:10.5pt))}}
        })
        table(columns:(1fr,)*n,table.header(repeat,table.hline(stroke:1.5pt),..first.children,table.hline(stroke:.5pt)),..it.children.slice(1),table.hline(stroke:1.5pt))
      }else{it}
    };f
  }
  set table(stroke:none,align:center+horizon,inset:(x:3pt,y:4pt),rows:20pt)
  show table:set text(font:face,size:10.5pt)
  show table:set par(first-line-indent:0pt,leading:0pt,spacing:0pt)
  set math.equation(supplement:[式],number-align:right)
  show math.equation.where(block:true):it=>pad(left:24pt,align(left,it))
  show footnote.entry:set text(font:face,size:9pt)
  show footnote.entry:set par(first-line-indent:0pt)
  let reset()={counter(figure.where(kind:image)).update(0);counter(figure.where(kind:table)).update(0);counter(math.equation).update(0)}
  let series(items,app:false)={
    let n=0
    for x in items{
      if root(x){
        if n>0 or app{new()};reset();n+=1
        if app{let h=heading([附录#n　#x.body],numbering:none);let tag=x.at("label",default:none);if tag==none{h}else{[#h#tag]};counter(heading).update((n,0))}
        else{x}
      }else{
        let q=calc.max(1,n)
        set heading(numbering:if app{(..ys)=>numbering("1.1",..ys.pos())}else{chapter})
        set figure(numbering:k=>if app{[附#(q)-#k]}else{numbering("1-1",q,k)})
        set math.equation(numbering:k=>if app{[（附#(q)-#k）]}else{[（#(q)-#k）]})
        x
      }
    }
  }
  series(body)
  if (slots.at("bibliography",default:none) not in (none,[],[ ])){title([参考文献],{
    set text(size:10.5pt);({render-bib((slots.at("bib_manual", default: none)), hanging-indent:2em, leading:(10.5pt / 4), entry-spacing:0pt);if slots.bib_entries.len()>0{oni-bib-default(entries:slots.bib_entries,mode:"hanging",hanging-indent:2em,leading:(10.5pt / 4),entry-spacing:0pt)}})
  })}
  if "appendix" in slots{
    let r=nodes(slots.appendix);let first=r.position(root)
    if first==none{series((heading([]),)+r,app:true)}
    else{
      let intro=r.slice(0,first)
      if intro.len()>0 and repr(intro.last().func())=="context"{intro.pop()}
      series((r.at(first),)+intro+r.slice(first+1),app:true)
    }
  }
  if "index" in slots{title([索引],slots.index)}
  if not blind and "acknowledgements" in slots{title([致　　谢],slots.acknowledgements)}
  if not ug and blind and "achievements-blind" in slots{title([攻读学位期间的科研项目及主要科研成果],slots.at("achievements-blind"))}
  if not ug and not blind{
    if "biography" in slots or "publications" in slots{title([作者简介],{slots.at("biography",default:[]);slots.at("publications",default:[])})}
    title([学位论文数据集],{
      if "dataset" in slots{slots.dataset}else{
        set text(size:10.5pt)
        let pairs=(
          ("密级",g("confidentiality")),
          ("中图分类号",g("classification")),
          ("UDC",g("udc")),
          ("论文资助",g("funding")),
          ("学位授予单位名称",school),
          ("学位授予单位代码","10337"),
          ("学位类型",dtype),
          ("学位级别",degree),
          ("论文题名",meta.title),
          ("关键词",meta.keywords_list.join("，")),
          ("论文语种",g("thesis_language")),
          ("并列题名",g("title_en")),
          ("作者姓名",name),
          ("学号",p("student_id")),
          ("培养单位名称",department),
          ("培养单位代码",g("department_code")),
          ("培养单位地址",g("department_address")),
          ("邮政编码",g("postcode")),
          ("学科专业",major),
          ("研究方向",g("research")),
          ("学制",g("program_length")),
          ("学位授予年",g("year")),
          ("论文提交日期",g("date")),
          ("导师姓名",p("advisor")),
          ("职称",p("advisor_rank")),
          ("评阅人",g("reviewers")),
          ("答辩委员会主席",g("chair")),
          ("答辩委员会成员",g("members")),
          ("电子版论文提交格式",g("submission_media")),
          ("电子版论文出版（发布）者",g("publisher")),
          ("电子版论文出版（发布）地",g("publisher_place")),
          ("版权声明",g("copyright")),
          ("论文总页数",context {let end=query(<zjut-end>).at(0,default:none);str(if end==none{here().page()}else{end.location().page()})}))
        table(columns:(1.08fr,1.42fr,1.08fr,1.42fr),rows:auto,stroke:.5pt,align:left+horizon,..pairs.map(((k,v))=>([#k],[#v])).flatten())
      }
    })
    [#metadata(none)<zjut-end>]
    if g("spine")==true{leaf({
      let xs=(name,degree+major,school,g("year"));let count=xs.map(x=>x.clusters().len()).sum()
      let scale=calc.min(14pt,610pt/calc.max(1,count)-1pt)
      let stack-letters(t)=stack(dir:ttb,spacing:1pt,..t.clusters().map(a=>text(a,font:sans,size:scale,weight:"bold")))
      align(center,{stack-letters(xs.at(0));v(.8fr);stack-letters(xs.at(1));v(.8fr);stack-letters(xs.at(2));v(.6fr);stack-letters(xs.at(3))})
    },m:(top:30mm,bottom:30mm,x:30mm))}
  }
}
