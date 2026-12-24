#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults
  let g(k)=meta.at(k,default:"")
  let s(k)=slots.at(k,default:none)
  let has(k)=s(k) not in (none,[])
  let blind=meta.is_blind
  let names=if blind{()}else{meta.authors.map(a=>a.name)}
  let who=names.join("、")
  let safe(k)=if blind{""}else{g(k)}
  let cw=(..latin-serif,..zh-serif)
  let paper=(paper:"a4",margin:(top:25.4mm,bottom:25.4mm,x:28mm))
  let pb()=pagebreak(weak:true)
  let tx(c,size:12pt,w:"regular")=text(c,size:size,font:cw,weight:w)
  let title(c,size:16pt)=align(center,tx(c,size:size,w:"bold"))
  let field(c)=block(width:100%,stroke:(bottom:.5pt),inset:(bottom:3pt),align(center,tx(c,size:14pt)))
  let frame(c)=block(width:100%,stroke:.55pt,inset:8pt,breakable:true,c)
  let label(c)=block(sticky:true,below:7pt,tx(c,w:"bold"))
  set document(title:meta.title,author:names)
  set text(font:cw,size:12pt,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:0pt,leading:7pt,spacing:7pt,justify:false)
  set page(..paper,header:none,footer:none)
  page(..paper,header:none,footer:none,{
    v(19mm);title([闽 江 大 学],size:26pt);v(9mm)
    title([硕士研究生学位论文开题报告],size:22pt);v(22mm)
    align(center,block(width:148mm,grid(columns:(37mm,1fr),column-gutter:3mm,row-gutter:19pt,align:left+bottom,
      ..((([论文题目：],meta.title),([学生姓名：],who),([年级/学号：],(g("year"),safe("student_id")).filter(x=>x!="").join(" / ")),
       ([指导教师：],safe("supervisor")),([申请学位：],[工商管理硕士]),([所在学院：],[新华都商学院]),
       ([学科专业：],[工商管理]),([研究方向：],g("research_field")),([填表日期：],g("date")))
       .map(((a,b))=>(tx(a,size:18pt),field(b))).flatten()))))
    v(1fr);align(center,tx([闽江大学研究生处],size:14pt))
    if g("cover_date")!=""{v(5pt);align(center,tx(g("cover_date"),size:14pt))}
    v(12mm)
  })
  page(..paper,header:none,footer:none,{
    v(22mm);title([说　　明],size:20pt);v(22mm)
    set par(first-line-indent:(amount:2em,all:true),leading:9pt,spacing:9pt,justify:true)
    [抓好研究生学位论文开题报告工作是保证学位论文质量的一个重要环节。为加强对研究生培养的过程管理，规范研究生学位论文的开题报告，特印发此表。]
    parbreak();[首次开题一般应在入学后第三学期或第四学期举行，研究生应主动与导师协商，完成学位论文的开题报告。]
    parbreak();[参照以下提纲撰写，要求内容翔实、清晰，层次分明，标题突出。]
    parbreak();[研究生需在学科点内报告，听取意见，进行论文开题论证。]
    parbreak();[研究生论文开题论证通过后，在本表末签名后将此表交所在学院教学办公室备查。]
    parbreak();[本表使用双面打印，一式三份。]
  })
  set page(..paper,header:none,footer:context align(center,tx(counter(page).display("1"),size:9pt)),numbering:"1")
  counter(page).update(1)
  label([一．简况])
  let mark(on)=box(width:8pt,height:8pt,stroke:.5pt,if on{align(center+horizon,tx([×],size:8pt))}else{[]})
  let m0=mark(g("mode")=="full")
  let m1=mark(g("mode")=="part")
  table(columns:(27mm,1fr,15mm,1fr,24mm,1fr),stroke:.55pt,inset:5pt,align:center+horizon,
    [姓　名],who,[性别],safe("sex"),[出生年月],safe("birth_month"),
    [学　号],safe("student_id"),[培养方式],table.cell(colspan:3,[#m0 全日制　　#m1 非全日制]),
    [学生类别],table.cell(colspan:5,[#mark(false) 学术硕士　　#mark(true) 专业硕士]),
    [题目（中文）],table.cell(colspan:5,meta.title),[题目（英文）],table.cell(colspan:5,g("title_en")),
    [报 告 摘 要],table.cell(colspan:5,align(left,if has("abstract"){
      set text(size:16pt);set par(first-line-indent:(amount:2em,all:true),leading:8pt,spacing:8pt,justify:true)
      s("abstract")
    }else{v(36mm)})),
    [主题词（中文）],table.cell(colspan:5,meta.keywords_list.join(" ")),
    [主题词（英文）],table.cell(colspan:5,meta.keywords_en_list.join(" / ")))
  pb()
  set heading(numbering:"1.1")
  show heading:h=>context{
    let p=if h.numbering==none{[]}else{[#numbering(h.numbering,..counter(heading).at(h.location()))#box(width:1em)]}
    block(sticky:true,above:10pt,below:6pt,tx(p+h.body,w:"bold"))
  }
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.caption:set par(first-line-indent:0pt,leading:6pt,spacing:6pt)
  frame({
    label([二．选题依据]);label([１．阐述该选题的背景与研究意义，分析该研究课题的研究现状及趋势。])
    if has("rationale"){s("rationale")}else{s("body")}
  })
  frame({
    label([２．国内外主要参考文献])
    if has("bibliography") and (slots.at("bibliography",default:none) not in (none,[],[ ])){
      render-bib(s("bibliography"),size:12pt,leading:7pt,entry-spacing:7pt)
    }else{v(14mm)}
  })
  let fields=(("goals",[三．研究内容]),("methods",[四．研究方法与技术路线]),("innovation",[五．课题研究的挑战或创新之处]),("schedule",[六．研究工作进度安排]))
  for (k,t) in fields{frame({label(t);if has(k){s(k)}else{v(13mm)}})}
  if has("rationale"){s("body")}
  if not blind{
    frame({label([七．已取得的与论文研究内容相关的成果]);if has("research-results"){s("research-results")}else{v(13mm)}})
    frame({label([导师意见]);if has("advisor-review"){s("advisor-review")}else{v(25mm)}
      align(right,[导师签名：　　　　　　　年　月　日])
    })
    v(13pt);align(right,[研究生签名：　　　　　　　年　月　日])
  }
  if has("appendix"){pb();heading([附页],numbering:none);counter(heading).update(0);set heading(numbering:"A.1");s("appendix")}
}
