#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults
  let g(k)=meta.at(k,default:"")
  let c(k)=slots.at(k,default:[])
  let blind=meta.is_blind
  let ns=if blind{()}else{meta.authors.map(x=>x.name)}
  let pr(k)=if blind{""}else{g(k)}
  let pro=g("degree_type")=="professional"
  let doctor=g("degree_type")=="academic_doctor"
  let full=g("enrollment_type")=="full"
  let face=zh-serif+latin-serif
  set text(font:face,size:12pt,top-edge:1em,bottom-edge:0pt,lang:"zh")
  set par(leading:6pt,spacing:6pt,justify:true,first-line-indent:(amount:2em,all:true))
  set document(title:meta.title,author:ns)
  let sheet=(paper:"a4",margin:(y:25.4mm,x:31.75mm),header:none,footer:none,numbering:none)
  let nc(x)=block({set par(first-line-indent:0pt,justify:false);x})
  let bold(x,n:12pt)=nc(text(x,font:zh-sans,size:n,weight:"bold"))
  let cb(ok)=box(width:8pt,height:8pt,baseline:1pt,stroke:.6pt,if ok{align(center,text([✓],size:8pt))}else{[]})
  let rule(x)=block(width:100%,stroke:(bottom:.45pt),inset:(bottom:3pt),nc(x))
  let leaf(x)=page(..sheet,x)
  leaf({
    if not pro{align(right,nc([学号：#pr("student_id")]))}
    v(26mm)
    align(center,bold([新疆农业大学],n:24pt))
    v(10mm)
    align(center,bold(if pro{[专业学位研究生论文开题报告]}else{[硕（博）士研究生论文开题报告]},n:22pt))
    v(1fr);align(center,bold([题目：#meta.title],n:16pt));v(1fr)
    let mode=[#cb(full)全日制　#cb(not full)非全日制]
    let rows=if pro{
      (([学生姓名],ns.join("、")),([学　　号],pr("student_id")),([所在学院],pr("college")),
       ([专业学位类型],g("program")),([领　域],g("specialty")),([学习方式],mode),
       ([入学时间],pr("admission")),([导师姓名],pr("advisor")))
    }else{
      (([所在学院],pr("college")),([一级学科],g("program")),([学科方向],g("specialty")),([学生姓名],ns.join("、")),
      ([培养层次],[#cb(doctor)博士　#cb(not doctor)硕士]),([学　　制],g("years")),
      ([入学时间],pr("admission")),([导师姓名],pr("advisor")),([学习方式],mode))
    }
    grid(columns:(35mm,1fr),row-gutter:10pt,..rows.map(((a,b))=>(nc(a),rule(b))).flatten())
    v(1fr);align(center,nc([新疆农业大学研究生院制]))
    align(center,nc([填表时间　#pr("date")]))
  })
  if not blind and g("signed_pledges_pdf")!=""{
    oni-embed-pdf-pages(g("signed_pledges_pdf"),pages:range(1,meta.at("signed_pages",default:2)+1))
  }else if not blind{
    leaf({
      align(center,bold([新疆农业大学研究生科研诚信与学术规范承诺书],n:16pt));v(16pt)
      [为促进优良校风、学风建设，遏止学术不端，营造求真务实的学术氛围，本人郑重承诺:

一、树立诚信品质，遵循学术道德，保护知识产权，努力培养自己求真务实、勇于创新、坚韧不拔、严于律己的治学态度和学术精神，成为良好学术风气的维护者、严谨治学的力行者、优良学术道德的传承者。

二、自觉学习并严格遵守国家有关法律法规和学校相关管理规定，若有违背学术诚信行为，自愿接受学校有关纪律处分:

1.在撰写学位论文及进行其它学术活动时，充分尊重他人劳动成果和知识产权；具实检索相关文献，不抄袭、剽窃、侵吞他人的研究成果。

2.引证他人研究成果（含著述、结论或学术观点等）做到实事求是，注明出处。所引用的部分不能构成自己学术作品的主要部分或者实质部分。

3.参与署名的学术成果发表时，依据各合作者在研究过程中的贡献大小具实署名和承担责任。合作成果发表时，征得合作者的同意并签名审阅。未经他人许可，不擅自使用他人署名。

4.发表科研成果时如实说明成果的资助背景。

5.不在未参加实际研究的成果中署名；不一稿多投。

6.不伪造或篡改实验数据、调查结果。不伪造注释，不伪造创新成果。

7.在导师的指导下自己完成相关论文等成果的撰写，不请他人代写或代替他人撰写论文。

8.如实报告个人学术经历、学术成果，不伪造证书、专家鉴定意见或其他学术证明材料。如实描述研究成果的科技含量、经济价值和社会影响。客观对待学术评价及学术批评。

9.严格遵守国家法律法规和学校相关文件对保密论文的规定。

10.不做其它有违科研诚信与学术道德的行为。不协助他人进行有违学术道德的行为。

三、本人已认真学习和领会承诺书内容和要求，并承诺严格遵守。

四、本承诺书由研究生本人签名。已授予学位或因故终止学籍研究生被追溯在读期间涉及的科研诚信与学术规范问题，按学校相关管理规定处理。]
      v(16pt);align(right,nc([承诺人签名：　　　　　\ 日期：　　　　　　　]))
    })
    leaf({
      align(center,bold([新疆农业大学研究生导师承诺书],n:16pt));v(22pt)
      [本人承诺在研究生（研究生姓名）在学期间，将监督其遵守科研诚信和学术规范，认真指导其完成学业，保证其论文和其他科研成果中的内容都是真实的，不存在抄袭或者剽窃行为。]
      v(20pt);align(right,nc([导师签名：　　　　　　\ 日期：　　　　　　　]))
    })
  }
  set page(..sheet)
  let form(label,content)=block(width:100%,stroke:.6pt,inset:9pt,breakable:true,{
    block(sticky:true,below:8pt,bold(label))
    content
  })
  let sub(x,y)={block(sticky:true,below:6pt,bold(x));y;v(8pt)}
  set heading(numbering:"1.1")
  show heading:it=>block(sticky:true,above:8pt,below:6pt,bold(it))
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.caption:set text(font:face,size:10.5pt)
  show figure.caption:set align(center)
  show figure.caption:set par(first-line-indent:0pt,leading:5.25pt,spacing:5.25pt)
  form([一、立论依据],{
    c("rationale")
    if slots.bibliography not in (none,[]){render-bib(slots.bibliography,size:10.5pt,leading:5.25pt,entry-spacing:5.25pt)}
  })
  pagebreak(weak:true)
  form([二、研究方案],{
    sub([2.1 研究目标、研究内容、拟解决的关键问题],slots.body)
    sub([2.2 拟采取的研究方法、技术路线、实验方案及可行性分析],c("required-methods"))
    sub([2.3 研究条件（包括原有的研究基础和预备试验、调研简况）],c("basis"))
    sub([2.4 论文撰写进度和预期成果],c("schedule"))
  })
  if not blind{
    pagebreak(weak:true)
    form([三、论文选题评议],{
      c("panel-review");v(12mm)
      align(right,nc([考核主持人签字：　　　　 年　　月　　日]))
      v(10pt)
      nc([考核组成员])
      table(columns:(1fr,1.3fr,1.3fr,1.5fr,1fr),inset:(x:4pt,y:5pt),stroke:.45pt,
        [姓　名],[研究方向],[职称、职务],[工作单位],[签　名],
        ..range(15).map(_=>[　]))
      if "panel-members" in slots{c("panel-members")}
      v(9pt);nc([参加开题报告的总人数：#g("attendees")])
      v(12pt);nc(if pro{[学位评定分委员会意见：]}else{[（院系）学位评定分委员会意见：]})
      c("degree-committee-opinion");v(12mm)
      align(right,nc([签字（盖章）：　　　　 年　　月　　日]))
    })
  }
}
