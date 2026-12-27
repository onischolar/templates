#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  let blind=meta.is_blind
  let g(k)=meta.at(k,default:"")
  let evidence=g("output")=="evidence"
  let names=if blind{()}else{meta.authors.map(a=>a.name)}
  let leader=names.first(default:"")
  let font=(..latin-serif,..zh-serif)
  let pg=(paper:"a4",margin:(x:77.5pt,top:74pt,bottom:63pt),header:none,footer:none,numbering:none)
  let cover=(paper:"a4",margin:(left:51pt,right:51pt,top:66pt,bottom:64pt),header:none,footer:none,numbering:none)
  let next()=pagebreak(weak:true)
  let fmt(c,n:12pt,b:false)=text(c,font:font,size:n,weight:if b{"bold"}else{"regular"})
  let ctr(c,n:16pt)=align(center,fmt(c,n:n,b:true))
  let txt(c)=block(width:100%,{set par(first-line-indent:0pt,justify:false,leading:4pt,spacing:4pt);c})
  let field(c)=block(width:100%,inset:(bottom:2pt),stroke:(bottom:.45pt),c)
  let take(k)=slots.at(k,default:[])
  let rows(s)=s.split("\n").filter(x=>x!="").map(x=>x.replace("；",";").split(";"))
  let mark(s)=if s{[☑]}else{[□]}
  let sub(c)=block(width:100%,sticky:true,above:9pt,below:4pt,txt(fmt(c,n:12pt,b:true)))
  let frame(c,h:36pt)=block(width:100%,inset:(x:5pt,y:4pt),stroke:.5pt,
    if c==[]{v(h)}else{c})
  let sign(l)=align(right,txt([#l #h(28mm) 年　月　日]))
  let date(k)=if g(k)==""{[　　年　月　日]}else{g(k)}
  let kinds=("创新训练","创业训练","创业实践")
  let levels=("国家级","省级","校级")
  let member-table()={
    let supplied=rows(g("members"))
    let known=supplied.map(x=>x.first())
    let people=supplied+names.filter(x=>x not in known).map(x=>(x,))
    let count=calc.max(5,people.len())
    set text(size:10.5pt)
    set par(first-line-indent:0pt,justify:false,leading:3.5pt,spacing:3.5pt)
    let header=if blind{()}else{(
      table.cell(rowspan:count+1,align:center+horizon)[项\目\主\要\研\究\人\员],
      [序号],[姓名],[学号],[专业班级],[所在学院],[项目分工],
      ..range(count).map(i=>{
        let person=people.at(i,default:())
        (str(i+1),..range(5).map(n=>person.at(n,default:"")))
      }).flatten(),
    )}
    table(columns:(22pt,45pt,62pt,58pt,76pt,88pt,1fr),align:center+horizon,
      stroke:.5pt,inset:(x:3pt,y:3.3pt),
      table.cell(colspan:2)[项目名称],
      table.cell(colspan:3,meta.title),[项目类型],
      stack(dir:ttb,spacing:2pt,..kinds.map(x=>[#x#mark(g("project_type")==x)])),
      table.cell(colspan:2)[成果形式],table.cell(colspan:2,g("outcome")),[立项时间],table.cell(colspan:2,date("start_date")),
      table.cell(colspan:2)[完成时间],table.cell(colspan:2,date("end_date")),[验收时间],table.cell(colspan:2,date("review_date")),
      ..header)
  }
  show:oni-academic-defaults
  show std.heading: set text(size:12pt)
  set document(title:meta.title,author:names)
  set text(font:font,size:12pt,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),justify:true,leading:5pt,spacing:5pt)
  if not blind{
    page(..cover,{
      set par(first-line-indent:0pt,leading:5pt,spacing:5pt,justify:false)
      if not evidence{
        fmt([附件 5],n:15pt,b:true);v(12pt);ctr([大学生创新创业训练项目结题报告书],n:16pt);v(120pt)
      }else{
        place(top+left,dx:23pt,dy:-10pt,image("hnust-wordmark.png",width:180pt))
        v(74pt);ctr([大学生创新创业训练计划项目],n:22pt);v(77pt)
        ctr([研究成果],n:22pt);v(62pt)
        align(center,fmt([（#levels.map(x=>[#mark(g("level")==x)#x]).join(h(7pt))）],n:14pt))
        v(34pt)
      }
      let fields=(
        ([项 目 名 称：],meta.title),([项 目 编 号：],g("project_id")),([项目负责人：],leader),
        ..if evidence{(([项目组成员：],names.slice(calc.min(names.len(),1)).join("、")),)}else{()},
        ([专 业 班 级：],g("class_name")),([所 在 学 院：],g("college")),([起 止 年 月：],g("started_and_ended")),
        ([电　　话：],g("phone")),([E-mail：],g("email")),([填 表 日 期：],g("form_date")))
      align(center,grid(columns:(95pt,274pt),row-gutter:if evidence{10pt}else{16pt},
        ..fields.map(((k,x))=>(fmt(k,n:14pt,b:true),field(fmt(x,n:14pt)))).flatten()))
      if not evidence{v(1fr);ctr([湖南科技大学],n:14pt);v(84pt)}
    })
  }
  set page(..pg)
  if evidence{
    if not blind{
      ctr([湖南科技大学创新创业学院制],n:16pt);next()
      enum([只填写立项后取得且与项目相关的真实成果。],
        [各项附相应扫描件、截图或证明。],
        [没有成果的类别删去，不留空栏目。],
        [将成果附件合成单独 PDF，与附件 6 一并交学院。])
      next()
      for (k,t) in (("papers",[论文成果]),("intellectual-property",[知识产权]),("awards",[竞赛获奖]),
        ("media",[媒体报道]),("transfer",[成果转化]),("commercial",[商业经营]),("funding",[基金支持])){
        if k in slots {ctr(t);v(8pt);slots.at(k);next()}
      }
    }
    slots.body
  }else{
    sub([一、基本情况]);member-table()
    sub([二、项目执行情况简介]);frame(take("execution")+take("abstract")+take("abstract-en"),h:104pt)
    sub([三、研究总结报告]);frame(take("summary")+slots.body,h:103pt)
    sub([四、经费使用情况]);frame({
      let a=g("budget_totals").replace("；",";").split(";")
      txt([经费合计 #a.at(0,default:"") 元，其中，学校配套资助 #a.at(1,default:"") 元，学院（所）配套资助 #a.at(2,default:"") 元，其他经费 #a.at(3,default:"") 元。])
      txt([经费支出情况：]);if take("spending")==[]{v(42pt)}else{take("spending")}
    })
  }
  if slots.bibliography not in (none,[]){sub([参考文献]);render-bib(slots.bibliography)}
  if "appendix" in slots{sub([附页]);slots.appendix}
  if not blind and not evidence{
    if "acknowledgements" in slots{slots.acknowledgements}
    sub([五、学院评审意见]);frame({take("college-opinion");v(30pt);sign([专家组组长（签章）：])})
    sub([六、学校创新创业训练计划领导小组审核意见])
    frame({take("approval");v(30pt);sign([负责人（签章）：])})
  }
}
