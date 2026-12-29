#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show: oni-academic-defaults
  let m(k)=meta.at(k,default:"")
  let names=if meta.is_blind {()} else {meta.authors.map(a=>a.name)}
  let paper=(paper:"a4",margin:(x:90pt,y:72pt),header:none,footer:none,numbering:none)
  let kai=(..zh-kai,..latin-serif)
  let song=(..zh-serif,..latin-serif)
  let hei=(..zh-sans,..latin-sans)
  let foot=align(center,context text(counter(page).display("1"),font:latin-serif,size:9pt))
  set page(..paper)
  set document(title:meta.title,author:names)
  set text(font:song,lang:"zh",size:12pt,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:0pt,leading:6pt,spacing:6pt)
  set heading(numbering:"1.1.")
  let base-line=.5pt
  let boxed(body)=block(width:100%,stroke:base-line,inset:(x:5pt,y:6pt),breakable:true,body)
  let title-row(body)=block(width:100%,stroke:base-line,inset:(x:5pt,y:8pt),breakable:false,text(body,weight:"bold"))
  if not meta.is_blind {
    page(..paper,{
      v(30pt);align(center,image("wordmark.jpeg",alt:"上海电机学院校徽及中英文校名",width:299pt));v(11pt)
      align(center,text([硕士研究生学位论文开题报告],font:hei,size:26pt))
      v(126pt)
      let labels=("论　文　题　目","类别（领域）","研　究　方　向","校　内　导　师","企业导师及单位","学　　　　　号","姓　　　　　名","学　　　　　院","论文起止年限","申 请 开 题 日 期")
      let data=(meta.title,m("degree_field"),m("research_direction"),m("advisor"),m("company_advisor"),m("student_id"),names.join("、"),m("college"),m("research_dates"),if m("application_date")=="" {[　年　月　日]} else {m("application_date")})
      align(center,block(width:349pt,grid(columns:(120pt,1fr),rows:(34pt,),align:left+bottom,
        ..labels.zip(data).map(((a,b))=>(text(a,size:15pt),block(width:100%,stroke:(bottom:.5pt),inset:(bottom:3pt),text(b,size:15pt)))).flatten())))
    })
  }
  page(..paper,{
    v(36pt);align(center,text([上海电机学院研究生处],size:14pt,weight:"bold"));v(94pt)
    align(center,text([开题报告填写事项],size:18pt));v(48pt)
    set text(size:14pt)
    set par(first-line-indent:(amount:2em,all:true),leading:17.2pt,spacing:17.2pt,justify:true)
    [一、填写必须实事求是，字迹要端正、清楚。填写内容字体为：楷体小四号，行距为1.25倍；签字必须用蓝、黑墨水笔，如篇幅不够可另附纸。]
    parbreak()
    [二、本报告的第一至第六部分由研究生本人填写（字数要求根据培养方案规定），其余部分由导师、开题报告考核小组、学院负责人填写。]
    parbreak()
    [三、开题考核由二级学院统一组织，对开题答辩不通过的要在1个月再次进行开题，重新开题答辩通过后，正式进入论文撰写阶段。]
  })
  if not meta.is_blind {
    page(..paper,{
      set text(size:14pt)
      set par(leading:21pt,spacing:21pt,justify:true,first-line-indent:(amount:2em,all:true))
      v(89pt)
      [本课题涉及的内容（包括实验数据、计算机程序、导师未公开发表的研究成果及心得等），除在毕业论文中所发表的之外，本人保证：未经导师正式同意，五年内不以任何形式向第三方公开。]
      v(45pt)
      align(center,stack(dir:ttb,spacing:19pt,[研 究 生（签字）　　　　　],[校内导师（签字）　　　　　],[企业导师（签字）　　　　　],[日期：　　年　　月　　日]))
    })
  }
  set page(..paper,footer:foot,footer-descent:69%)
  counter(page).update(1)
  if meta.is_blind {align(center,text(meta.title,size:16pt,weight:"bold"));v(15pt)}
  let reply(body)={
    set text(font:kai,size:12pt)
    set par(leading:3pt,spacing:3pt,justify:true,first-line-indent:(amount:2em,all:true))
    body
  }
  let prompt(label,key,minimum:0pt)={
    if label!=[] {text(label,weight:"bold");parbreak()}
    block(width:100%,height:if slots.at(key,default:[])==[] {minimum} else {auto},breakable:true,reply(slots.at(key,default:[])))
  }
  title-row[一、课题选题背景及意义]
  boxed({prompt([1.1 课题来源],"proposal-1-1",minimum:68pt); prompt([1.2 选题背景及意义],"proposal-1-2",minimum:78pt)})
  title-row[二、国内外研究现状（文献综述）]
  boxed({prompt([2.1],"proposal-2-1",minimum:68pt);prompt([2.2],"proposal-2-2",minimum:68pt)})
  title-row[三、课题主要研究内容]
  boxed({
    if slots.at("proposal-3",default:[])==[] {reply(slots.body)}
    else {reply(slots.proposal-3)}
  })
  title-row[四、实施方案（论文拟采用的实施方案、关键技术、研究过程中可能遇到的问题及解决措施、创新和预期成果）]
  boxed({
    prompt([4.1 实施方案],"proposal-4-1",minimum:48pt)
    prompt([4.2 关键技术],"proposal-4-2",minimum:48pt)
    prompt([4.3 研究过程中可能遇到的问题和解决措施],"proposal-4-3",minimum:48pt)
    prompt([4.4 创新和预期成果],"proposal-4-4",minimum:48pt)
  })
  title-row[五、工作进度安排（包括文献阅读、方案设计与实现、计算与实验、论文撰写等）]
  if slots.at("proposal-schedule",default:[])!=[] {boxed(reply(slots.proposal-schedule))}
  else {
    table(columns:(105pt,1fr),rows:(auto,84pt),stroke:base-line,inset:(x:5pt,y:7pt),
      [起止日期],align(center,[课 题 阶 段 工 作 进 度]),[],[])
  }
  title-row[六、参考文献（要求30篇以上，其中至少15篇外文文献，近5年文献不少于15篇）]
  boxed({if slots.bibliography not in (none,[]) {reply(render-bib(slots.bibliography))} else {v(40pt)}})
  if (slots.at("proposal-3",default:[])!=[] and slots.body!=[]) or "appendix" in slots {
    title-row[附纸]
    boxed({
      if slots.at("proposal-3",default:[])!=[] {reply(slots.body)}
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
      if "appendix" in slots{render-appendix(slots.appendix,transform:c=>reply(c))}
    })
  }
  page(..paper,{
    title-row[七、开题意见]
    let signature=[签字：#h(65pt) 日期：　年　月　日]
    table(columns:(31pt,1fr),stroke:base-line,inset:8pt,
      align(center,[校内导师意见]),[ #v(105pt) #align(right,signature)],
      align(center,[企业导师意见]),[ #v(105pt) #align(right,signature)],
      align(center,[开题考核组意见]),[
        开题报告时间：#linebreak()
        专家人数：　　人#v(7pt)
        审查结果：□ 通过　　□ 不通过#v(7pt)
        （同意　　人；不同意　　人）#v(20pt)
        考核组组长签名：#h(55pt) 日期：　年　月　日
      ],
      align(center,[备注]),block(height:36pt,[]))
    v(18pt)
    title-row[八、学位论文开题报告评议表]
    boxed[报告时间及地点：　　年　月　日　　时，　　　　　　　室]
    boxed[考核组对开题报告的意见（包括选题意义、设计方案、关键技术、工作量、工作进度安排、参考文献等扼要记录）：#v(95pt)]
    table(columns:(46pt,58pt,55pt,1fr,70pt),inset:6pt,stroke:base-line,align:center+horizon,
      table.cell(colspan:5)[开题考核组成员],[],[姓名],[职称],[单位],[签字],
      ..([组长],..range(5).map(_=>[组员]),[秘书]).map(x=>(x,[],[],[],[])).flatten())
    boxed[学院审核意见：#v(30pt) #align(right,[负责人：　　　　　　#v(11pt) 日期：　　年　月　日])]
  })
}
