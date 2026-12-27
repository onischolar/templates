#import "/__oni__/bib.typ": render-bib
#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": oni-bib-default
#let oni-template(meta:(:),slots:(:))={
 show:oni-academic-defaults
 let named=not meta.is_blind
 let authors=if named {meta.authors.map(a=>a.name)}else{()}
 let val(k,private:false)={let x=meta.at(k,default:none);if x==none or (private and not named) {""}else{str(x)}}
 let txt(x,s:14pt,b:false,f:zh-fangsong)=text(font:f,size:s,weight:if b {"bold"}else{"regular"},top-edge:s,bottom-edge:0pt,[#x])
 let cover-label(name,value)=grid(columns:(76pt,1fr,0pt),align:top+left,txt(name),txt(value),box(width:0pt,height:43.3pt))
 let c(x)=block(above:0pt,below:0pt,width:100%,align(center,x))
 let ink(x)=block(above:0pt,below:0pt,x)
 let note(label,x,height:0pt)=grid(columns:(36pt,1fr,0pt),align:top+left,txt(label),x,box(width:0pt,height:height))
 let span(n,x)=table.cell(colspan:n,x)
 let section(x)=block(sticky:true,above:0pt,below:0pt,c(txt(x,b:true)))
 let date()=[　　年　　月　　日]
 let signed(label,seal:false)=block(width:100%,breakable:false)[#pad(left:if seal {121pt}else{154pt},txt([#label：#if seal {[　　　　（公章）]}]))#parbreak()#pad(left:224pt,txt(date()))]
 let title=if val("achievement_name")=="" {meta.title}else{val("achievement_name")}
 let category=val("achievement_type")
 let certificate=meta.at("include_commitment",default:false)==true and named
 set document(title:meta.title,author:authors)
 set page(paper:"a4",margin:(x:90pt,y:72pt),header:none,footer:none,numbering:none)
 set text(font:zh-fangsong,lang:"zh",size:14pt,top-edge:14pt,bottom-edge:0pt)
 show heading: set text(size:14pt)
 set par(first-line-indent:0pt,leading:17.2pt,spacing:17.2pt)
 v(138.4pt)
 c(txt([常州大学创新成果替代毕业论文],s:22pt,b:true,f:zh-serif))
 v(24.8pt)
 c(txt([（设计）申请书],s:22pt,b:true,f:zh-serif))
 v(98.5pt)
 stack(spacing:0pt,
  cover-label([成果名称：],title),cover-label([成果类型：],category),
  cover-label([学　　院：],val("college",private:true)),cover-label([姓　　名：],authors.join("、")),
  cover-label([指导教师：],val("advisor",private:true)),
  cover-label([申请日期：],if val("application_date")=="" {box(width:238pt,stroke:(bottom:.5pt),align(center,txt(date())))}else {txt(val("application_date"))}),
 )
 pagebreak(weak:true)
 v(41.6pt)
 c(txt([填报说明],s:18pt,b:true,f:zh-serif))
 v(62.2pt)
 {
  set par(first-line-indent:(amount:22pt,all:true),leading:22.1pt,spacing:21.3pt)
  [1. 成果支撑材料以及创新成果替代毕业论文（设计）报告须作为申请书的附件同时提交，团队形式的成果须指导教师书面签字授权书。]
  parbreak()
  [2. 申请书须由学院审核通过、签署意见、盖章后，统一提交至教务处备案。]
  parbreak()
  [3. 成果类型分为学科竞赛成果、科研学术成果、创新创业实践成果、产业创新成果。]
  parbreak()
  [4. 成果完成时间指成果达到替代本科毕业论文（设计）标准的时间，如学科竞赛成果以获奖证书时间为准，发明专利以正式获得授权时间为准。]
  parbreak()
  [5. 成果形式分为个人独立成果以及团队合作成果。]
  parbreak()
  [6. 成果贡献分为独立作者/完成人/负责人，第一作者/完成人/负责人。]
 }
 pagebreak(weak:true)
 let labels=(69.1pt,)*6
 let v0(x)=grid(columns:(1fr,0pt),align:left+horizon,x,box(width:0pt,height:31.7pt))
 let edge=.5pt
 ink(table(columns:labels,align:left+horizon,stroke:edge,inset:(x:5.5pt,top:0pt,bottom:7pt),
  span(6,v0(c(txt([申请人基本情况],b:true)))),
  v0(txt([学生姓名])),txt(authors.join("、")),txt([性　别]),txt(val("gender",private:true)),txt([出生年月]),txt(val("birth_month",private:true)),
  v0(txt([学　号])),txt(val("student_id",private:true)),txt([班　级]),txt(val("class_name",private:true)),txt([指导老师]),txt(val("advisor",private:true)),
  span(6,v0(c(txt([创新实践成果信息],b:true)))),
  v0(txt([成果名称])),span(5,txt(title)),v0(txt([成果类型])),span(2,txt(category)),txt([完成时间]),span(2,txt(if val("completion_date")=="" {date()}else{val("completion_date")})),
  v0(txt([成果形式])),span(2,txt(val("achievement_form"))),txt([成果贡献]),span(2,txt(val("contribution_role"))),
 ))
 show raw.where(block:true):oni-raw-block
 show figure.where(kind:table):set figure.caption(position:top)
 show figure.where(kind:table):set figure(supplement:[表])
 show figure.where(kind:image):set figure(supplement:[图])
 set heading(numbering:"1.1")
 set math.equation(numbering:"(1)")
 let narrative={
  txt([成果简介及申报理由（包含成果基本信息、成果内容概述、与专业的关联性、个人核心贡献、成果的创新点与应用价值；申请依据、成果质量与水平、成果替代论文可行性、承诺与保证。不超过 800 字。）])
  parbreak()
  txt([一、成果简介],b:true)
  let prompts=(
   ("background",[成果背景（阐述成果的研究背景、目的与意义）]),
   ("approach",[技术/理论路径（阐述成果采用的技术路线、理论方法、实验方案等）]),
   ("contribution",[个人核心贡献（详细说明本人在成果中的具体贡献，包括承担的工作、解决的关键问题、取得的创新性成果等）]),
   ("innovation",[创新点（凝练成果的创新之处，包括理论创新、技术创新、应用创新等）]),
   ("fit",[与所学专业的关联性分析（系统分析成果与所学专业培养目标、毕业要求的对应关系，说明成果如何支撑专业核心知识、能力与素质的达成）]),
   ("value",[应用前景与价值（阐述应用前景、经济或社会效益）]),
  )
  for (i,(k,label)) in prompts.enumerate(){
   note("1."+str(i+1),block(breakable:true)[#txt(label)#if val(k)!="" {parbreak();txt(val(k))}],height:81pt)
  }
  txt([二、申报理由],b:true)
  parbreak()
  if val("application_reason")!="" {txt(val("application_reason"))}else{
   txt([根据《常州大学本科生创新实践成果替代毕业论文（设计）管理办法（试行）》第 #"______" 条第 #"______" 款；或《药学院 生物与食品工程学院本科生创新创业成果替代毕业设计（论文）实施办法（试行）》第 #"______" 条第 #"______" 款。#linebreak()具体条件：#"______"；见刊/获奖/授权/结题/落地采纳：#"______"；级别：#"______"；质量与水平：#"______"。])
  }
  if slots.body!=[] {parbreak();slots.body}
  if (slots.at("bibliography",default:none) not in (none,[],[ ])) {
   block(sticky:true,txt([参考文献],b:true))
   ({render-bib(slots.at("bib_manual",default:none), leading:5pt, entry-spacing:5pt);if slots.bib_entries.len()>0{oni-bib-default(mode:"hanging",entries:slots.bib_entries,leading:5pt,entry-spacing:5pt)}})
  }
  if "appendix" in slots {slots.appendix}
 }
 ink(table(columns:(1fr,),stroke:edge,inset:(x:5.5pt,top:3pt,bottom:7pt),table.cell(breakable:true,align:left+top,block(breakable:true,narrative))))
 pagebreak(weak:true)
 let approval(label,content,signature,min:71pt,seal:false)=ink(table(columns:(1fr,),stroke:edge,inset:(x:5.5pt,top:3pt,bottom:7pt),
  table.cell(section(label)),
  table.cell(breakable:true,align:left+top,block(breakable:true)[#content#v(min)#signed(signature,seal:seal)]),
 ))
 approval([申请人承诺书],if certificate {[我承诺对本人填写的申请书内容的真实性负责，保证没有任何政治性、思想性、科学性、规范性问题和侵犯知识产权的争议，亦未用于其他学分课程替代。]}else{[]},[学生签字],min:86pt)
 approval([指导教师意见],txt(val("advisor_opinion",private:true)),[指导教师签字],min:40pt)
 approval([学院审核意见],txt(val("college_opinion",private:true)),[学院分管领导签字],min:40pt,seal:true)
}
