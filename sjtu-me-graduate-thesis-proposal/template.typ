#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  let blind=meta.is_blind
  let names=if blind{()}else{meta.authors.map(a=>a.name)}
  let g(k)=meta.at(k,default:"")
  let base=(paper:"a4",margin:(x:25.4mm,top:25.4mm,bottom:25.4mm))
  let cn=(..latin-serif,..zh-serif)
  let bi(a,b)=[#a #text(b,font:latin-serif)]
  let dual(a,b)=[#a#linebreak()#text(b,font:latin-serif)]
  let ctr(c,n:14pt,w:"bold")=align(center,text(c,font:cn,size:n,weight:w))
  let txt(c)=block(width:100%,{set par(first-line-indent:0pt,leading:5pt,spacing:5pt,justify:false);c})
  let br()=pagebreak(weak:true)
  let cover-value(c)=block(width:94mm,inset:(bottom:3pt),stroke:(bottom:.45pt),txt(c))
  show:oni-academic-defaults
  set document(title:meta.title,author:names)
  set text(font:cn,size:12pt,top-edge:1em,bottom-edge:0pt)
  set par(leading:8pt,spacing:8pt,first-line-indent:(amount:2em,all:true),justify:true)
  if not blind{
    page(..base,header:none,footer:none,numbering:none,{
      set par(first-line-indent:0pt,justify:false)
      align(center,image("university.png",width:283.2pt));v(11mm);ctr([研究生学位论文开题报告],n:26pt)
      v(4pt);ctr([Graduate Thesis/Dissertation Proposal],n:15pt)
      v(12mm)
      align(center,grid(columns:(45mm,94mm),row-gutter:4pt,align:left+horizon,
       txt(bi([学号],[Student ID])),cover-value(g("student_id")),txt(bi([姓名],[Name])),cover-value(names.join("、")),
       txt(dual([学生类别],[Degree Program])),cover-value(g("degree_program")),txt(dual([学习形式],[Study Mode])),cover-value(g("study_mode")),
       txt(bi([导师],[Supervisor(s)])),cover-value(g("advisor")),txt(bi([专业],[Major])),cover-value(g("major")),
       txt(bi([论文题目],[Thesis title])),cover-value(meta.title),
       txt(bi([学院],[School])),cover-value(g("school")),txt(bi([开题日期],[Date])),cover-value(g("date")),
       txt(bi([开题地点],[Venue])),cover-value(g("venue"))))
    })
  }
  set page(..base,header:none,footer:context ctr(counter(page).display("1"),n:10pt,w:"regular"),
    footer-descent:7mm,numbering:none)
  counter(page).update(1)
  let src=(
    ("国家自然科学基金课题","NSFC Research Grants"),
    ("国家社会科学基金","National Social Science Fund of China"),
    ("国家重大科研专项","National Key Research Projects"),
    ("其他纵向科研课题","Other Governmental Research Grants"),
    ("企业横向课题","R&D Projects from Industry"),
    ("自拟课题","Self-proposed Project"),
    ("其它","Other"),
  )
  table(columns:(51mm,1fr),stroke:.55pt,inset:6pt,align:left+horizon,
    txt(dual([论文题目],[Proposed Title])),txt(meta.title),
    txt(dual([研究课题来源],[Source of Research Project])),
    txt({
      bi([请在合适选项前画勾。],[Please select the proper option.])
      for (a,b) in src{parbreak();[#if g("project_source")==a{[☑]}else{[☐]} #bi(a,b) #if a=="其它" and g("project_source")==a{g("other_source")}]}
    }))
  v(12pt)
  txt(strong(bi([1、国内外研究进展、现状、挑战与意义],[Research progress, current status, challenges and significance])))
  txt(bi([请在文中标注参考文献。博士生不少于10,000汉字，硕士生不少于5,000汉字。],
    [Cite your sources. At least 8,000 words for doctoral students or 4,000 for master’s students if written in English.]))
  if "abstract" in slots{slots.abstract}
  if "abstract-en" in slots{slots.at("abstract-en")}
  slots.body
  if slots.bibliography not in (none,[]){
    txt(strong(bi([参考文献],[References])))
    render-bib(slots.bibliography,size:12pt,leading:8pt,entry-spacing:8pt)
  }
  let part(k,a,b)=if k in slots or not blind{
    v(8pt);block(sticky:true,txt(strong(bi(a,b))))
    if k in slots{slots.at(k)}else{v(6mm)}
  }
  part("research-objectives",[2、课题研究目标、主要研究内容和拟解决的关键问题。],[Research objectives, main contents and key issues to be solved.])
  part("research-methods",[3、拟采取的研究方法、研究方案及可行性分析。],[Research methods, approach and feasibility analysis.])
  part("novelties",[4、课题的创新点。],[Novelties of the proposed topic.])
  part("research-schedule",[5、计划进度、预期成果。],[Research schedule and expected outcomes.])
  part(if blind{"publications-blind"}else{"prior-work"},[6、与课题有关的工作积累、已有的研究工作成绩。],[Prior experience and related achievements.])
  if "appendix" in slots{v(8pt);txt(strong(bi([附录],[Appendix])));slots.appendix}
  if not blind{
    if "acknowledgements" in slots{slots.acknowledgements}
    v(9mm)
    block(breakable:false,{
      bi([本人承诺：开题报告中的内容真实无误，若有不实，愿承担相应的责任和后果。],
        [I hereby declare and confirm that the details provided in this form are valid and accurate. If anything untruthful is found, I will bear the corresponding liabilities and consequences.])
      v(8mm);txt(grid(columns:(1fr,1fr),[学生签字 / Signature of Student：],align(right,[日期 / Date：#g("sign_date")])))
    })
  }
}
